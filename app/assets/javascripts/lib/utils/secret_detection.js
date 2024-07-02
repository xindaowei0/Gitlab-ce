import { confirmAction } from '~/lib/utils/confirm_via_gl_modal/confirm_via_gl_modal';
import { helpPagePath } from '~/helpers/help_page_helper';
import { __, n__, sprintf } from '~/locale';
import { spriteIcon } from '~/lib/utils/common_utils';
import sensitiveDataPatterns from './secret_detection_patterns';

const defaultContentType = 'content';

const documentationHref = helpPagePath(
  'user/application_security/secret_detection/pipeline/index',
  {
    anchor: 'warnings-for-potential-leaks-in-text-content',
  },
);

export const i18n = {
  title: (count) =>
    n__(
      'SecretDetection|Warning: Potential secret detected',
      'SecretDetection|Warning: Potential secrets detected',
      count,
    ),
  promptMessage: (count) =>
    n__(
      'SecretDetection|This %{contentType} appears to have the following secret in it. Are you sure you want to add this %{contentType}?',
      'SecretDetection|This %{contentType} appears to have the following secrets in it. Are you sure you want to add this %{contentType}?',
      count,
    ),
  primaryBtnText: __('Add %{contentType}'),
  secondaryBtnText: __('Edit %{contentType}'),
};

export const containsSensitiveToken = (message) => {
  const findings = [];

  for (const rule of sensitiveDataPatterns) {
    const regex = new RegExp(rule.regex, 'gi');
    const matches = message.match(regex);

    // eslint-disable-next-line no-continue
    if (!matches) continue;

    matches.forEach((match) => {
      findings.push({
        patternName: rule.name,
        matchedString: match,
      });
    });
  }

  return findings.length > 0 ? findings : null;
};

const redactString = (inputString) => {
  if (inputString.length <= 9) return inputString;

  const prefix = inputString.substring(0, 5); // Keep the first 5 characters
  const suffix = inputString.substring(inputString.length - 4); // Keep the last 4 characters
  const redactLength = inputString.length - prefix.length - suffix.length;

  return prefix + '*'.repeat(redactLength) + suffix;
};

const formatMessage = (findings, contentType) => {
  const defaultMessage = sprintf(i18n.promptMessage(findings.length), { contentType });

  const matchedTokens = findings.map(({ patternName, matchedString }) => {
    return `<li>${patternName}: ${redactString(matchedString)}</li>`;
  });

  let message = `${defaultMessage}<p><ul>${matchedTokens.join('')}</ul>`;

  message += `<a href="${documentationHref}" target="_blank" rel="noopener noreferrer">Learn more ${spriteIcon(
    'external-link',
    's16',
  )}</a>.`;

  return message;
};

export async function confirmSensitiveAction(findings = [], contentType = defaultContentType) {
  return confirmAction('', {
    title: i18n.title(findings.length),
    modalHtmlMessage: formatMessage(findings, contentType),
    primaryBtnVariant: 'danger',
    primaryBtnText: sprintf(i18n.primaryBtnText, { contentType }),
    secondaryBtnText: sprintf(i18n.secondaryBtnText, { contentType }),
    hideCancel: true,
  });
}
