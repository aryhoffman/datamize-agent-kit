// Drop-in flat config rules snippet to encourage strictness and hygiene
export default [
  {
    rules: {
      "@typescript-eslint/no-explicit-any": "warn",
      "no-console": ["warn", { allow: ["warn", "error"] }],
    },
  },
];
