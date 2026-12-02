import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';
import { click, find, findAll, visit } from '@ember/test-helpers';
import { frames } from 'dharanish-portfolio/data/gallery';
import { interestGroups } from 'dharanish-portfolio/data/interests';
import { projects } from 'dharanish-portfolio/data/projects';
import { exploring } from 'dharanish-portfolio/data/exploring';

/**
 * The site is a single-page SPA, so none of its content exists in index.html.
 * These tests are the only way to verify it actually renders — they run in a
 * real headless browser via testem.
 */
module('Acceptance | portfolio', function (hooks) {
  setupApplicationTest(hooks);

  test('every section is present and labelled', async function (assert) {
    await visit('/');

    for (const id of [
      'top',
      'about',
      'engineering',
      'projects',
      'visuals',
      'exploring',
      'contact',
    ]) {
      assert.dom(`#${id}`).exists(`#${id} renders`);
    }

    assert.dom('#hero-heading').hasAnyText('hero headline renders');
    assert
      .dom('#hero-heading')
      .containsText('Engineering systems.', 'technical register line');
    assert
      .dom('#hero-heading')
      .containsText('Capturing perspectives.', 'cinematic register line');

    assert
      .dom('#about-heading')
      .hasText('Curious by nature. Building by practice.');
    assert.dom('#engineering-heading').hasText('Things I explore.');
    assert.dom('#projects-heading').hasText("Things I've built.");
    assert.dom('#visuals-heading').hasText('Beyond the screen.');
    assert.dom('#exploring-heading').hasText('Always in progress.');
    assert
      .dom('#contact-heading')
      .hasText('Have something interesting to build?');

    assert.dom('footer').containsText('Built with curiosity');
  });

  test('all data renders at the expected counts', async function (assert) {
    await visit('/');

    assert
      .dom('#engineering h3')
      .exists(
        { count: interestGroups.length },
        'one heading per interest group',
      );

    const interestItems = findAll('#engineering li');
    assert.strictEqual(
      interestItems.length,
      interestGroups.reduce((n, g) => n + g.items.length, 0),
      'every interest item renders',
    );

    assert
      .dom('#projects h3')
      .exists({ count: projects.length }, 'one heading per project');

    assert
      .dom('#visuals ul li button')
      .exists({ count: frames.length }, 'one button per gallery frame');

    assert
      .dom('#exploring dt')
      .exists({ count: exploring.length }, 'one journal entry per topic');
  });

  test('no repository link is invented for projects without one', async function (assert) {
    await visit('/');

    const withRepo = projects.filter((p) => p.repo).length;
    assert
      .dom('#projects a[href*="github.com"]')
      .exists({ count: withRepo }, 'source links only where a repo URL is set');
  });

  test('gallery placeholders are labelled as empty, not as real work', async function (assert) {
    await visit('/');

    const emptyFrames = frames.filter((f) => !f.src);
    const placeholders = findAll('#visuals [role="img"]');
    assert.strictEqual(
      placeholders.length,
      emptyFrames.length,
      'every empty frame is still a placeholder',
    );

    for (const el of placeholders) {
      assert.ok(
        el.getAttribute('aria-label')?.startsWith('Empty frame'),
        'placeholder announces itself as empty',
      );
    }
  });

  test('a case study expands and collapses', async function (assert) {
    await visit('/');

    const toggle = find('#projects button[aria-controls]');
    assert.ok(toggle, 'a case study toggle exists');
    assert.dom(toggle).hasAttribute('aria-expanded', 'false');

    const panelId = toggle!.getAttribute('aria-controls')!;
    assert.dom(`#${panelId}`).hasAttribute('data-open', 'false');

    await click(toggle!);
    assert.dom(toggle).hasAttribute('aria-expanded', 'true');
    assert.dom(`#${panelId}`).hasAttribute('data-open', 'true');
    assert
      .dom(`#${panelId}`)
      .containsText('GalleryShip started from a problem');

    await click(toggle!);
    assert.dom(toggle).hasAttribute('aria-expanded', 'false');
  });

  test('the gallery filter narrows the grid', async function (assert) {
    await visit('/');

    const filmmaking = frames.filter((f) => f.category === 'Filmmaking').length;

    const buttons = findAll('#visuals [role="group"] button');
    const target = buttons.find((b) => b.textContent?.trim() === 'Filmmaking');
    assert.ok(target, 'the Filmmaking filter exists');

    await click(target!);

    assert.dom(target).hasAttribute('aria-pressed', 'true');
    assert
      .dom('#visuals ul li button')
      .exists({ count: filmmaking }, 'only Filmmaking frames remain');
  });

  test('the lightbox opens, steps between frames and closes', async function (assert) {
    await visit('/');

    assert.dom('dialog.lightbox').exists('the lightbox element is present');
    assert.dom('dialog.lightbox').doesNotHaveAttribute('open');

    await click('#visuals ul li:first-child button');
    assert.dom('dialog.lightbox').hasAttribute('open', '', 'lightbox opened');

    const total = String(frames.length).padStart(2, '0');
    const first = frames[0]!;
    assert.dom('dialog.lightbox').containsText(first.caption);
    assert.dom('dialog.lightbox').containsText(`01 / ${total}`);

    await click('dialog.lightbox button[aria-label="Next frame"]');
    assert.dom('dialog.lightbox').containsText(`02 / ${total}`);
    assert.dom('dialog.lightbox').containsText(frames[1]!.caption);

    await click('dialog.lightbox button[aria-label="Previous frame"]');
    assert.dom('dialog.lightbox').containsText(`01 / ${total}`);

    await click('dialog.lightbox button[aria-label="Close frame"]');
    assert
      .dom('dialog.lightbox')
      .doesNotHaveAttribute('open', 'lightbox closed');
  });

  test('the mobile menu opens and closes', async function (assert) {
    await visit('/');

    assert.dom('[role="dialog"][aria-label="Menu"]').doesNotExist();

    await click('button[aria-label="Open menu"]');
    assert.dom('[role="dialog"][aria-label="Menu"]').exists('menu opened');
    assert
      .dom('[role="dialog"][aria-label="Menu"]')
      .containsText('Projects', 'menu lists the sections');

    await click('button[aria-label="Close menu"]');
    assert
      .dom('[role="dialog"][aria-label="Menu"]')
      .doesNotExist('menu closed');
  });

  test('the design system actually applied', async function (assert) {
    await visit('/');

    // Guards the Embroider virtual-CSS trap: if Tailwind stops processing the
    // stylesheet, these resolve to defaults and the whole design is gone.
    const styles = getComputedStyle(document.body);
    assert.strictEqual(
      styles.backgroundColor,
      'rgb(236, 230, 223)',
      'body background token applied (#ece6df)',
    );
    assert.strictEqual(
      styles.color,
      'rgb(20, 34, 32)',
      'body text token applied',
    );

    const header = find('header')!;
    const headerStyles = getComputedStyle(header);
    assert.strictEqual(
      headerStyles.backgroundColor,
      'rgb(113, 5, 8)',
      'header background applied (#710508)',
    );
    assert.notStrictEqual(
      headerStyles.backgroundColor,
      styles.backgroundColor,
      'header background and body background are distinctly different',
    );

    const heading = find('#engineering-heading')!;
    assert.ok(
      getComputedStyle(heading).fontFamily.includes('Space Grotesk'),
      'technical register uses Space Grotesk',
    );

    const cinematic = find('#visuals-heading')!;
    assert.ok(
      getComputedStyle(cinematic).fontFamily.includes('Instrument Serif'),
      'cinematic register uses Instrument Serif',
    );
  });

  test('admin dashboard authentication and tab navigation', async function (assert) {
    await visit('/admin');

    assert
      .dom('[data-admin-login]')
      .exists('Custom admin login component is mounted');
    assert.dom('#admin-email').exists('Admin email field is present');
    assert.dom('#admin-password').exists('Admin password field is present');

    // Simulate authenticated admin session
    sessionStorage.setItem('dharanish_admin_auth', 'true');
    await visit('/');
    await visit('/admin');

    assert
      .dom('header')
      .containsText('ADMIN DASHBOARD', 'unlocks admin dashboard');
    assert
      .dom('h2')
      .containsText('Project Work', 'defaults to projects manager tab');

    // Tab switching
    await click('nav button:nth-of-type(2)');
    assert
      .dom('h2')
      .containsText('Visual Gallery Frames', 'switches to gallery tab');

    await click('nav button:nth-of-type(4)');
    assert
      .dom('h2')
      .containsText('Site Profile & Metadata', 'switches to site profile tab');

    sessionStorage.removeItem('dharanish_admin_auth');
  });
});
