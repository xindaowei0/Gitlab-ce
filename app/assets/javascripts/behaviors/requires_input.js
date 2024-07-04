/**
 * When called on a form with input fields with the `required` attribute, the
 * form's submit button will be disabled until all required fields have values.
 *
 * @example
 * <form class="js-requires-input">
 *   <input type="text" required="required">
 *   <button type="submit" value="Submit">
 * </form>
 */
export const initRequiresInput = () => {
  Array.from(document.querySelectorAll('form.js-requires-input')).forEach((form) => {
    const fields = form.querySelectorAll(
      'input[required=required], select[required=required], textarea[required=required]',
    );
    const button = form.querySelector('button[type=submit], input[type=submit]');

    const requireInput = () => {
      const hasEmptyFields = Array.from(fields).some((field) => !field.value);

      if (hasEmptyFields) {
        button.setAttribute('disabled', 'disabled');
        button.classList.add('disabled');
      } else {
        button.removeAttribute('disabled');
        button.classList.remove('disabled');
      }
    };

    form.addEventListener('change', requireInput);
    form.addEventListener('input', requireInput);
    requireInput();
  });
};
