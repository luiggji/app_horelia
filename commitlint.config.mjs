// Conventional Commits da Horélia (CLAUDE.md, seção 10; docs/engineering/WORKFLOW.md, seção 2.3).

const scopes = [
  'cliente', 'negocios', 'ui', 'core', 'data', 'db', 'functions', 'auth', 'booking',
  'catalog', 'search', 'notifications', 'payments', 'specs', 'adr', 'design',
  'research', 'config', 'ci', 'deps', 'release',
];

// Todo commit sai no nome do dono, sem marca de IA (CLAUDE.md, seção 10).
const forbiddenTrailers = /^(co-authored-by|claude-session):/im;
const forbiddenMentions = /generated with \[?claude/i;

export default {
  extends: ['@commitlint/config-conventional'],
  plugins: [
    {
      rules: {
        'no-ai-attribution': ({ raw }) => [
          !forbiddenTrailers.test(raw ?? '') && !forbiddenMentions.test(raw ?? ''),
          'remova Co-Authored-By, Claude-Session e menções a IA: o commit sai só no nome do dono',
        ],
      },
    },
  ],
  rules: {
    'header-max-length': [2, 'always', 72],
    'scope-empty': [2, 'never'],
    'scope-enum': [2, 'always', scopes],
    'no-ai-attribution': [2, 'always'],
  },
};
