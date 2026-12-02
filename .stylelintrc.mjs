export default {
  extends: ['stylelint-config-standard'],
  ignoreFiles: ['tmp/**', 'dist/**', 'node_modules/**'],
  rules: {
    // Tailwind v4 at-rules. stylelint-config-standard does not know them.
    'at-rule-no-unknown': [
      true,
      {
        ignoreAtRules: [
          'theme',
          'source',
          'utility',
          'variant',
          'custom-variant',
          'apply',
          'reference',
          'plugin',
          'config',
        ],
      },
    ],

    // Tailwind v4 pairs a font-size token with its line height using a double
    // dash (--text-meta--line-height), which is not kebab-case.
    'custom-property-pattern': null,

    // `@import 'tailwindcss'` is the documented form; url() breaks it.
    'import-notation': 'string',

    // The translucent tokens are authored as rgba() beside the hex palette so
    // the two read the same way. Converting them adds nothing.
    'color-function-alias-notation': null,
    'color-function-notation': null,
    'alpha-value-notation': null,

    // min-width has wider support than the range syntax, and Tailwind's own
    // generated media queries use it, so the file stays consistent.
    'media-feature-range-notation': null,

    'value-keyword-case': [
      'lower',
      { ignoreKeywords: ['optimizeLegibility', 'Georgia'] },
    ],
  },
};
