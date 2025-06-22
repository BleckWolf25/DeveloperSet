// eslint.config.js
import eslintPluginNode from 'eslint-plugin-n';
import js from '@eslint/js';

/** @type {import("eslint").Linter.FlatConfig[]} */
export default [
  js.configs.recommended,

  {
    languageOptions: {
      ecmaVersion: 'latest',
      sourceType: 'module',
    },
    linterOptions: {
      reportUnusedDisableDirectives: true,
    },
    rules: {
      // Stylistic (to match Prettier)
      'quotes': ['error', 'single', { avoidEscape: true }],
      'semi': ['error', 'always'],
      'arrow-parens': ['error', 'always'],
      'comma-dangle': ['error', 'always-multiline'],
      'object-curly-spacing': ['error', 'always'],
      'no-trailing-spaces': 'error',
      'eol-last': ['error', 'always'],

      // Common Node practices
      'no-console': 'warn',
      'no-var': 'error',
      'prefer-const': 'error',
      'no-undef': 'error',
    },
  },

  {
    plugins: {
      node: eslintPluginNode,
    },
    rules: {
      ...eslintPluginNode.configs['recommended'].rules,
    },
  },
];
