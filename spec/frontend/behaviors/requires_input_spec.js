import { setHTMLFixture, resetHTMLFixture } from 'helpers/fixtures';
import { initRequiresInput } from '~/behaviors/requires_input';

describe('initRequiresInput', () => {
  afterEach(() => {
    resetHTMLFixture();
  });

  const findButton = () => document.querySelector('button');
  const findForm = () => document.querySelector('form');
  const findInput = (className) => document.querySelector(className);

  it('disables button when any field is required', () => {
    setHTMLFixture(`
      <form class="js-requires-input">
        <input required="required">
        <button type="submit" value="Submit">
      </form>
    `);
    initRequiresInput();

    expect(findButton().disabled).toBe(true);
    expect(findButton().classList).toContain('disabled');
  });

  it('enables button when no field is required', () => {
    setHTMLFixture(`
      <form class="js-requires-input">
        <input type="text">
        <button type="submit" value="Submit">
      </form>
    `);
    initRequiresInput();

    expect(findButton().disabled).toBe(false);
    expect(findButton().classList).not.toContain('disabled');
  });

  it('enables button when all required fields are pre-filled', () => {
    setHTMLFixture(`
      <form class="js-requires-input">
        <input required="required" value="I have value">
        <button type="submit" value="Submit">
      </form>
    `);
    initRequiresInput();

    expect(findButton().disabled).toBe(false);
    expect(findButton().classList).not.toContain('disabled');
  });

  it('enables button when all required fields receive input', () => {
    setHTMLFixture(`
      <form class="js-requires-input">
        <input class="one" required="required">
        <input class="two" required="required">
        <button type="submit" value="Submit">
      </form>
    `);
    initRequiresInput();

    expect(findButton().disabled).toBe(true);
    expect(findButton().classList).toContain('disabled');

    findInput('.one').value = 'one';
    findForm().dispatchEvent(new Event('input'));

    expect(findButton().disabled).toBe(true);
    expect(findButton().classList).toContain('disabled');

    findInput('.two').value = 'two';
    findForm().dispatchEvent(new Event('input'));

    expect(findButton().disabled).toBe(false);
    expect(findButton().classList).not.toContain('disabled');
  });
});
