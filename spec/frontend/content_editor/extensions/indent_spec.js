import Indent from '~/content_editor/extensions/indent';
import { createTestEditor, triggerKeyboardInput } from '../test_utils';

describe('content_editor/extensions/indent', () => {
  let tiptapEditor;

  const indentation = '\u00a0\u00a0\u00a0\u00a0';

  beforeEach(() => {
    tiptapEditor = createTestEditor({ extensions: [Indent] });
  });

  const text = 'example text.';

  describe('indent', () => {
    it.each`
      input   | result                           | cursorPos
      ${''}   | ${indentation}                   | ${0}
      ${text} | ${indentation + text}            | ${0}
      ${text} | ${`exa${indentation}mple text.`} | ${4}
      ${text} | ${text + indentation}            | ${14}
    `('should insert indentation wherever the cursor is', ({ input, result, cursorPos }) => {
      tiptapEditor.commands.insertContent(input);
      tiptapEditor.commands.setTextSelection(cursorPos);

      triggerKeyboardInput({ tiptapEditor, key: 'Tab' });

      const { doc, selection } = tiptapEditor.state;
      const { $from } = selection;
      const content = doc.textBetween($from.before(), $from.after());

      expect(content).toBe(result);
    });

    describe('when text is selected', () => {
      beforeEach(() => {
        tiptapEditor.commands.insertContent(text);
      });

      it('should insert indentation before selected text and expand selected text to include indentation', () => {
        tiptapEditor.commands.setTextSelection({ from: 3, to: 7 });

        triggerKeyboardInput({ tiptapEditor, key: 'Tab' });

        const { doc, selection } = tiptapEditor.state;
        const { $from, $to } = selection;
        const content = doc.textBetween($from.before(), $from.after());
        const selectedText = doc.textBetween($from.pos, $to.pos);

        expect(content).toBe(`ex${indentation}ample text.`);
        expect(selectedText).toBe(`${indentation}ampl`);
      });
    });
  });

  describe('outdent', () => {
    const lineContentAfterShiftTab = () => {
      triggerKeyboardInput({ tiptapEditor, key: 'Tab', shiftKey: true });
      const { selection, doc } = tiptapEditor.state;
      const { $from } = selection;

      const lineContent = doc.textBetween($from.before(), $from.after());
      return lineContent;
    };

    it('should never take shift text into the previous line', () => {
      const content = `first line \nsecond line`;
      tiptapEditor.commands.insertContent(content);

      const secondLinePos = tiptapEditor.getText().indexOf('\n') + 1;
      tiptapEditor.commands.setTextSelection(secondLinePos);

      // spam shit+tab 20 times to make sure there are no side effects
      Array(20).forEach(() => {
        triggerKeyboardInput({ tiptapEditor, key: 'Tab', shiftKey: true });
      });

      const editorContent = tiptapEditor.getText();
      expect(editorContent).toBe(`first line \nsecond line`);
    });

    describe('basic outdent functionality', () => {
      const setupAndTest = (input, result, cursorPos = 0) => {
        tiptapEditor.commands.insertContent(input);

        tiptapEditor.commands.setTextSelection(cursorPos);
        expect(lineContentAfterShiftTab()).toBe(result);
      };

      it.each`
        input                   | result
        ${' '.repeat(10)}       | ${' '.repeat(6)}
        ${' '.repeat(3)}        | ${''}
        ${text}                 | ${text}
        ${' '.repeat(6) + text} | ${' '.repeat(2) + text}
        ${' '.repeat(4) + text} | ${text}
      `('should outdent correctly when the whitespace is after the cursor', ({ input, result }) => {
        setupAndTest(input, result);
      });

      it.each`
        input                   | result                  | cursorPos
        ${' '.repeat(10)}       | ${' '.repeat(6)}        | ${11}
        ${' '.repeat(3)}        | ${''}                   | ${4}
        ${text}                 | ${text}                 | ${13}
        ${' '.repeat(6) + text} | ${' '.repeat(2) + text} | ${7}
        ${' '.repeat(4) + text} | ${text}                 | ${5}
      `(
        'should outdent correctly when the whitespace is before the cursor',
        ({ input, result, cursorPos }) => {
          setupAndTest(input, result, cursorPos);
        },
      );

      it.each`
        input                   | result                  | cursorPos
        ${text}                 | ${text}                 | ${13}
        ${' '.repeat(6) + text} | ${' '.repeat(2) + text} | ${20}
        ${' '.repeat(4) + text} | ${text}                 | ${16}
        ${' '.repeat(2) + text} | ${text}                 | ${10}
      `(
        'should outdent correctly when the cursor is somewhere in the text',
        ({ input, result, cursorPos }) => {
          setupAndTest(input, result, cursorPos);
        },
      );
    });

    describe('outdentation precedence', () => {
      // the correct outdentation precedence is
      // 1. The whitespace after the cursor
      // 2. The whitespace before the cursor
      // 3. The whitespace before the first character

      it('should outdent with the correct precedence', () => {
        const content = ' '.repeat(10) + text;
        tiptapEditor.commands.insertContent(content);

        // should remove the white space after the cursor
        tiptapEditor.commands.setTextSelection(7);
        expect(lineContentAfterShiftTab()).toBe(' '.repeat(6) + text);

        // should remove 4 of the 6 whitespaces before the cursor
        expect(lineContentAfterShiftTab()).toBe(' '.repeat(2) + text);

        // should move the cursor to the end of the remaining text, then remove the remaining whitespace from in front of the first text
        tiptapEditor.commands.setTextSelection(16);
        expect(lineContentAfterShiftTab()).toBe(text);
      });
    });
  });
});
