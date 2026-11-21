import { modifier } from 'ember-modifier';

/**
 * Runs `callback` once the element is in the DOM, and calls whatever it
 * returns on teardown. Stands in for React's `useEffect(fn, [])` when a
 * component needs window-level listeners or an observer.
 *
 * Usage: <header {{onInsert this.setup}}>
 */
export default modifier(
  (
    element: HTMLElement,
    [callback]: [(element: HTMLElement) => (() => void) | void],
  ) => callback(element),
);
