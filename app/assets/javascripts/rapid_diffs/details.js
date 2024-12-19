export const initDetails = async (el, done) => {
  let observer;
  const open = () => {
    el.open = true;
    observer.disconnect();
  };

  observer = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        open();
      }
    });
  });

  observer.observe(el, { rootMargin: '500px' });

  await done;

  requestIdleCallback(open);
};
