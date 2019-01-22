# Importing Issues from CSV

> [Introduced](https://gitlab.com/gitlab-org/gitlab-ce/merge_requests/23532) in GitLab 11.7.

Issues can be imported to a project by uploading a CSV file. Supported fields are
`title` and `description`.

The user uploading the CSV file will be set as the author of the imported issues.

> **Note:** A permission level of `Developer` or higher is required to import issues.

To import issues:

1. Ensure your CSV file meets the [file format](#csv-file-format) requirements.
1. Navigate to a project's Issues List page.
1. If existing issues are present, use the import button at the top right of the issue list ![Import CSV button](img/issue_import.png).
1. For a project without any issues, click the button labeled **Import CSV** in the middle of the page.
1. Select the file and click **Import Issues**.

The file is processed in the background and a notification email is sent
to you once the import is completed.

## CSV File Format

### Header row

CSV files must contain a header row beginning with at least two columns, `title` and `description`, in that order.
If additional columns are present, they will be ignored.

### Column separator

The column separator is automatically detected from the header row.

Supported separator characters are: commas (`,`), semicolons (`;`), and tabs (`\t`).

### Row separator

Lines ending in either `CRLF` or `LF` are supported.

### Quote character

The double-quote (`"`) character is used to quote fields so you can use the column separator within a field. To insert
a double-quote (`"`) within a quoted field, use two double-quote characters in succession, i.e. `""`.

### Data rows

After the header row, succeeding rows must follow the same column order. The issue title is required while the
description is optional.

### File size

The file size cannot exceed 10 MB.

## Sample Data

```csv
title,description
My Issue Title,My Issue Description
Another Title,"A description, with a comma"
"One More Title","One More Description"
```
