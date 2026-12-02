import { modifier } from 'ember-modifier';

/**
 * Replaces Framer Motion's `useInView`. Adds `.is-visible` the first time the
 * element enters the viewport; the transition itself lives in tailwind.css on
 * `[data-reveal]`, so this only flips a class.
 *
 * Usage: <div data-reveal {{reveal}}> or {{reveal delay=120}} for ms stagger.
 */
export default modifier(
  (element: HTMLElement, _positional: [], named: { delay?: number }) => {
    if (named.delay) {
      element.style.transitionDelay = `${named.delay}ms`;
    }

    // Without IntersectionObserver, show the content rather than hide it.
    if (typeof IntersectionObserver === 'undefined') {
      element.classList.add('is-visible');
      return;
    }

    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            entry.target.classList.add('is-visible');
            observer.unobserve(entry.target);
          }
        }
      },
      { threshold: 0.06, rootMargin: '0px 0px -32px 0px' },
    );

    observer.observe(element);
    return () => observer.disconnect();
  },
);
