# Autocomplete Characters

When you start typing a word in a Markdown field with one of the following characters, GitLab progressively autocompletes against a set of matching values. Up to 5 of the most relevant matches are displayed in a popup list. When you select one of the matches, the value is entered in the field. The more characters you enter, the more precise the matches will be.

Autocomplete characters are useful when combined with [Quick Actions](https://docs.gitlab.com/ee/user/project/quick_actions.html).

| Character | Autocompletes |
| :-------- | :------------ |
| ~         | Label |
| %         | Milestone |
| @         | Users and groups |
| #         | Issue |
| !         | Merge request |
| &         | Epic |
| $         | Snippets |
| :         | Emoji |

## Example

In an issue comment, entering `@` would result in a popup list appearing, including the following users:  `able`, `arun`, `beetson`, `gcham`, `ltran`. If you continue to type, `@a`, the popup list would then only include users `able`, and `arun`, also any groups whose names start with `a`.
