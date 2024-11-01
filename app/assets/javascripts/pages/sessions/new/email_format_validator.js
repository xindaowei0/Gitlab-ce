import InputValidator from '~/validators/input_validator';

const hintMessageSelector = '.validation-hint';

export default class EmailFormatValidator extends InputValidator {
  constructor(opts = {}) {
    super();

    const container = opts.container || '';

    document
      .querySelectorAll(`${container} .js-validate-email`)
      .forEach((element) =>
        element.addEventListener('keyup', EmailFormatValidator.eventHandler.bind(this)),
      );
  }

  static eventHandler(event) {
    const inputDomElement = event.target;

    EmailFormatValidator.setMessageVisibility(inputDomElement, hintMessageSelector);
  }

  static setMessageVisibility(inputDomElement, messageSelector, isVisible = false) {
    const messageElement = inputDomElement.parentElement.querySelector(messageSelector);
    messageElement.classList.toggle('hide', !isVisible);
  }
}
