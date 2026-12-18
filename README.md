# gitmessage-template

A small commit-message template for repositories that handle webhook payloads. The template asks for a scope, keeps the subject short, and leaves room for notes about signing or delivery behavior.

Install it into your home directory:

```sh
./bin/install-commit-template.sh --target ~/.gitmessage --set-git-config
```

Use `--dry-run` to inspect the change first. Scope hints live in `config/scopes.txt` and can be printed by sourcing `lib/scope_hints.sh`.

Run the tests with `./tests/run_tests.sh`.
