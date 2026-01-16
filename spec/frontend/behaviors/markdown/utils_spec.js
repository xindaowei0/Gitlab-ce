import { toggleCheckbox } from '~/behaviors/markdown/utils';

describe('toggleCheckbox', () => {
  const rawMarkdown = `- [x] todo 1\n- [ ] todo 2`;

  it.each`
    assertionName | sourcepos     | checkboxChecked | oldLine           | newMarkdown
    ${'marks'}    | ${'2:1-2:12'} | ${true}         | ${'- [ ] todo 2'} | ${'- [x] todo 1\n- [x] todo 2'}
    ${'unmarks'}  | ${'1:1-1:12'} | ${false}        | ${'- [x] todo 1'} | ${'- [ ] todo 1\n- [ ] todo 2'}
  `(
    '$assertionName the checkbox at correct position',
    ({ sourcepos, checkboxChecked, oldLine, newMarkdown }) => {
      const result = toggleCheckbox({ rawMarkdown, sourcepos, checkboxChecked });
      expect(result.oldLine).toEqual(oldLine);
      expect(result.newMarkdown).toEqual(newMarkdown);
    },
  );

  const tableMarkdown = `
| t | table | t | table | t | table | t | table |
| - | ----- | - | ----- | - | ----- | - | ----- |
| 1 |  [ ]  | 2 |  [x]  | 3 |  [ ]  | 4 |  [x]  |
`;

  it('marks a table checkbox when precisely located', () => {
    expect(
      toggleCheckbox({ rawMarkdown: tableMarkdown, sourcepos: '4:9-4:9', checkboxChecked: true }),
    ).toEqual({
      oldLine: '| 1 |  [ ]  | 2 |  [x]  | 3 |  [ ]  | 4 |  [x]  |',
      newMarkdown: tableMarkdown.replace('1 |  [ ]', '1 |  [x]'),
    });
    expect(
      toggleCheckbox({ rawMarkdown: tableMarkdown, sourcepos: '4:33-4:33', checkboxChecked: true }),
    ).toEqual({
      oldLine: '| 1 |  [ ]  | 2 |  [x]  | 3 |  [ ]  | 4 |  [x]  |',
      newMarkdown: tableMarkdown.replace('3 |  [ ]', '3 |  [x]'),
    });
  });

  it('unmarks a table checkbox when precisely located', () => {
    expect(
      toggleCheckbox({
        rawMarkdown: tableMarkdown,
        sourcepos: '4:21-4:21',
        checkboxChecked: false,
      }),
    ).toEqual({
      oldLine: '| 1 |  [ ]  | 2 |  [x]  | 3 |  [ ]  | 4 |  [x]  |',
      newMarkdown: tableMarkdown.replace('2 |  [x]', '2 |  [ ]'),
    });
    expect(
      toggleCheckbox({
        rawMarkdown: tableMarkdown,
        sourcepos: '4:45-4:45',
        checkboxChecked: false,
      }),
    ).toEqual({
      oldLine: '| 1 |  [ ]  | 2 |  [x]  | 3 |  [ ]  | 4 |  [x]  |',
      newMarkdown: tableMarkdown.replace('4 |  [x]', '4 |  [ ]'),
    });
  });
});
