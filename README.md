# bird-ts-mode

An Emacs major mode for BIRD 2 and BIRD 3 configuration files. It uses
[tree-sitter-bird](https://github.com/bird-chinese-community/tree-sitter-bird)
for highlighting and indentation.

## Installation

Use Emacs 29.1 or later with Tree-sitter support. Check the maximum parser
ABI with `M-: (treesit-library-abi-version)`. The tagged grammar ships ABI 15.

For ABI 15, add the source below, evaluate it and run
`M-x treesit-install-language-grammar RET bird RET`.

```elisp
(add-to-list 'treesit-language-source-alist
             '(bird "https://github.com/bird-chinese-community/tree-sitter-bird" "v0.1.0"))
```

For ABI 14 on Linux, generate a matching parser with Tree-sitter CLI
0.25.10 and Node.js 24. Adjust the destination for a custom
`user-emacs-directory`.

```sh
git clone --depth 1 --branch v0.1.0 https://github.com/bird-chinese-community/tree-sitter-bird
cd tree-sitter-bird
tree-sitter generate --abi 14 -o build/abi14
mkdir -p ~/.emacs.d/tree-sitter
cc -O2 -fPIC -shared -Ibuild/abi14 build/abi14/parser.c -o ~/.emacs.d/tree-sitter/libtree-sitter-bird.so
```

Download [bird-ts-mode.el](https://github.com/bird-chinese-community/bird-ts-mode/releases/latest/download/bird-ts-mode.el)
and use `M-x package-install-file` on it. Open `bird.conf`, `bird2.conf`,
`bird3.conf`, `bird6.conf` or a file ending in `.bird`, `.bird2`, `.bird3` or
`.bird6`. Use `M-x bird-ts-mode` for other filenames.

## Language server

Install [`@birdcc/cli`](https://www.npmjs.com/package/@birdcc/cli) on Emacs'
executable search path. Run `M-x eglot` in a BIRD buffer to start
`birdcc lsp --stdio`.

## Tests

```sh
emacs -Q --batch -L . -l test/bird-ts-mode-test.el -f ert-run-tests-batch-and-exit
```

## License

[GPL-3.0-only](LICENSE)
