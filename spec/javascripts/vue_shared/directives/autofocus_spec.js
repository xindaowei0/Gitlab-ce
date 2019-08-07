import autofocus from '~/vue_shared/directives/autofocus';

/**
 * We're testing this directive's hooks as pure functions
 * since behaviour of this directive is highly-dependent
 * on underlying DOM methods.
 */
describe('Autofocus directive', () => {
  describe('with input visible on component render', () => {
    it('should set focus on input element', () => {
      setFixtures('<div id="container"><input id="inputel"/></div>');
      const el = document.querySelector('#inputel');

      spyOn(el, 'focus');

      autofocus.inserted(el);

      expect(el.focus).toHaveBeenCalled();
    });
  });

  describe('with input invisible on component render', () => {
    let el;

    beforeAll(() => {
      setFixtures('<div id="container" style="display: none;"><input id="inputel"/></div>');
      el = document.querySelector('#inputel');
    });

    it('should bind IntersectionObserver on input element', () => {
      spyOn(el, 'focus');

      autofocus.inserted(el);

      expect(el.visibilityObserver).toBeDefined();
      expect(el.focus).not.toHaveBeenCalled();
    });

    it('should stop IntersectionObserver on input element on unbind hook', () => {
      el.visibilityObserver = {
        disconnect: () => {},
      };
      spyOn(el.visibilityObserver, 'disconnect');

      autofocus.unbind(el);

      expect(el.visibilityObserver).toBeDefined();
      expect(el.visibilityObserver.disconnect).toHaveBeenCalled();
    });
  });
});
