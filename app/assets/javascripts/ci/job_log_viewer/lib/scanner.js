import { AnsiEvaluator } from './ansi_evaluator';

const SECTION_PREFIX = 'section_';
const SECTION_START = 'start';
const SECTION_END = 'end';
const SECTION_SEPARATOR = ':';

const ANSI_CSI = '\u001b[';
const CR_LINE_ENDING = '\r';

// Runner timestamped log lines have a header in the format of:
// - RFC3339Nano UTC timestamp
// - 2-digit hex encoded stream ID
// - A flag (O and E) representing stdout and stderr
// - Append flag '+' (plus) if the line was a continuation of the last and ' ' (blank space) if not.
const RUNNER_LOG_LINE_HEADER_REGEX =
  /(\d{4}-[01][0-9]-[0-3][0-9]T[0-2][0-9]:[0-5][0-9]:[0-5][0-9]\.[0-9]{6}Z) [0-9a-f]{2}[EO][+ ]/;
const RFC3339_DATETIME_LENGTH = 27;
const RUNNER_LOG_LINE_METADATA_LENGTH = 5;
const RUNNER_LOG_LINE_HEADER_LENGTH = RFC3339_DATETIME_LENGTH + RUNNER_LOG_LINE_METADATA_LENGTH;

const DATE_PLUS_T_LENGTH = 11; // 2024-05-30T
const TIME_WITH_DECIMALS_LENGTH = 8; // 00:00:00

const parseSection = (input, offset) => {
  const from = offset;
  let to = offset;

  for (; to < input.length; to += 1) {
    const c = input[to];

    // if we find CR, indicates ending of section line
    if (c === CR_LINE_ENDING) {
      to += 1;
      break;
    }
  }

  const section = input
    .slice(from, to)
    .split(SECTION_SEPARATOR)
    .map((s) => s.trim());
  if (section.length === 3) {
    return [section, to];
  }

  return [null, to];
};

const parseSectionOptions = (optionsStr = '') => {
  return optionsStr.split(',').reduce((acc, option) => {
    const [key, value] = option.split('=');
    return {
      ...acc,
      [key]: value,
    };
  }, {});
};

const parseAnsi = (input, offset) => {
  const from = offset;
  let to = offset;

  // find any number of parameter bytes (0x30-0x3f)
  for (; to < input.length; to += 1) {
    const c = input.charCodeAt(to);
    if (!(c >= 0x30 && c <= 0x3f)) {
      break;
    }
  }

  // any number of intermediate bytes (0x20–0x2f)
  for (; to < input.length; to += 1) {
    const c = input.charCodeAt(to);
    if (!(c >= 0x20 && c <= 0x2f)) {
      break;
    }
  }

  // single final byte (0x40–0x7e)
  const c = input.charCodeAt(to);
  if (c >= 0x40 && c <= 0x7e) {
    to += 1;
  }

  return [input.slice(from, to), to];
};

export default class {
  constructor() {
    this.ansi = new AnsiEvaluator();
    this.lines = [];
    this.content = [];
    this.sections = [];
    this.timestamped = null;
  }

  scan(rawLine) {
    let start = 0;
    let offset = 0;
    let time;
    let input = rawLine;
    let appendFlag = false;

    // console.log(rawLine);

    if (this.timestamped === null) {
      this.timestamped = Boolean(input.match(RUNNER_LOG_LINE_HEADER_REGEX));
    }

    if (this.timestamped) {
      time = `${input.slice(DATE_PLUS_T_LENGTH, DATE_PLUS_T_LENGTH + TIME_WITH_DECIMALS_LENGTH)}Z`;
      appendFlag = input[RUNNER_LOG_LINE_HEADER_LENGTH - 1] === '+';
      input = input.slice(RUNNER_LOG_LINE_HEADER_LENGTH);
    }

    // console.log(input);

    while (offset < input.length) {
      if (input.startsWith(ANSI_CSI, offset)) {
        this.append(input.slice(start, offset));

        let op;
        [op, offset] = parseAnsi(input, offset + ANSI_CSI.length);

        this.ansi.evaluate(op);

        start = offset;
      } else if (input.startsWith(SECTION_PREFIX, offset)) {
        this.append(input.slice(start, offset));

        let section;
        [section, offset] = parseSection(input, offset + SECTION_PREFIX.length);

        if (section !== null) {
          this.handleSection(section[0], section[1], section[2]);
        }

        start = offset;
      } else {
        offset += 1;
      }
    }

    this.append(input.slice(start, offset));

    // this is the current section we are in
    const section = this.sections[this.sections.length - 1];

    if (appendFlag) {
      const { content } = this;
      this.content = [];

      const lastLine = this.lines[this.lines.length - 1];

      lastLine.content.push(...content);
      lastLine.sections = this.sections.map(({ name }) => name).slice(0, -1);

      if (section?.start) {
        lastLine.header = section.name;
        lastLine.options = section.options;
        section.start = false;
      }
    } else {
      const { content } = this;
      this.content = [];

      // end of section emits immediately
      if (!section?.start) {
        this.lines.push({
          sections: this.sections.map(({ name }) => name),
          content,
          time,
        });
      } else {
        this.lines.push({
          header: section.name,
          options: section.options,
          sections: this.sections.map(({ name }) => name).slice(0, -1),
          content,
          time,
        });
        section.start = false;
      }
    }

    // console.log(JSON.parse(JSON.stringify(this.lines)));
  }

  append(text) {
    if (text.length === 0) {
      return;
    }

    this.content.push({
      style: this.ansi.getClasses(),
      text,
    });
  }

  handleSection(type, time, name) {
    switch (type) {
      case SECTION_START: {
        const section = { name, time, start: true };

        // Find options of a section with shape: section_name[key=value]
        const optsFrom = name.indexOf('[');
        const optsTo = name.lastIndexOf(']');
        if (optsFrom > 0 && optsTo > optsFrom) {
          section.name = name.substring(0, optsFrom);
          section.options = parseSectionOptions(name.substring(optsFrom + 1, optsTo));
        }

        this.sections.push(section);
        break;
      }
      case SECTION_END: {
        if (this.sections.length === 0) {
          return;
        }

        const section = this.sections[this.sections.length - 1];
        if (section.name === name) {
          const duration = time - section.time;
          this.content.push({ section: name, duration });
          this.sections.pop();
        }
        break;
      }
      default:
    }
  }
}
