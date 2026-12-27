;;; bird-ts-mode.el --- BIRD routing configurations with Tree-sitter -*- lexical-binding: t; -*-

;; Copyright (C) 2026 BIRD Chinese Community
;; Author: BIRD Chinese Community
;; URL: https://github.com/bird-chinese-community/bird-ts-mode
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))
;; Keywords: languages, tools
;; SPDX-License-Identifier: GPL-3.0-only

;;; Commentary:

;; Install the bird grammar from tree-sitter-bird and open bird.conf.
;; Run M-x eglot to start birdcc if it is installed on PATH.

;;; Code:

(require 'treesit)

(defvar bird-ts-mode-syntax-table
  (let ((table (make-syntax-table)))
    (modify-syntax-entry ?# "< b" table)
    (modify-syntax-entry ?\n "> b" table)
    (modify-syntax-entry ?/ ". 14" table)
    (modify-syntax-entry ?* ". 23" table)
    (modify-syntax-entry ?_ "w" table)
    table))

(defun bird-ts-mode--rules ()
  "Return font lock rules for BIRD configurations."
  (treesit-font-lock-rules
   :language 'bird :feature 'comment
   '((comment) @font-lock-comment-face)
   :language 'bird :feature 'string
   '([(string) (bytestring_literal)] @font-lock-string-face)
   :language 'bird :feature 'definition
   '((function_declaration name: (identifier) @font-lock-function-name-face)
     (filter_declaration name: (identifier) @font-lock-function-name-face)
     (protocol_declaration name: (identifier) @font-lock-variable-name-face)
     (template_declaration name: (identifier) @font-lock-variable-name-face)
     (define_declaration name: (identifier) @font-lock-constant-face)
     (table_declaration name: (identifier) @font-lock-variable-name-face))
   :language 'bird :feature 'keyword
   '(["router" "id" "include" "define" "protocol" "local" "neighbor"
      "role" "as" "range" "port" "import" "export" "keep" "filtered"
      "limit" "action" "route" "table" "attribute" "template" "debug"
      "thread" "group" "log" "function" "filter" "if" "then" "else"
      "return" "case" "where" "accept" "reject"] @font-lock-keyword-face)
   :language 'bird :feature 'type
   '([(channel_type) (table_type) (protocol_variant)] @font-lock-type-face
     (protocol_declaration protocol_type: (identifier) @font-lock-type-face)
     (template_declaration template_type: (identifier) @font-lock-type-face))
   :language 'bird :feature 'literal
   '([(number) (ipv4_literal) (ipv6_literal) (prefix_literal)
      (range_literal) (mac_literal) (route_distinguisher)] @font-lock-number-face
     [(bool_literal) (all_clause) (none_clause) "internal" "external"]
     @font-lock-constant-face)
   :language 'bird :feature 'call
   '((function_call name: (identifier) @font-lock-function-call-face))))

;;;###autoload
(define-derived-mode bird-ts-mode prog-mode "BIRD"
  "Edit BIRD 2 and BIRD 3 routing configurations."
  (unless (treesit-ready-p 'bird t)
    (user-error "Install a compatible tree-sitter-bird grammar first"))
  (treesit-parser-create 'bird)
  (setq-local comment-start "# ")
  (setq-local comment-end "")
  (setq-local indent-tabs-mode nil)
  (setq-local treesit-font-lock-settings (bird-ts-mode--rules))
  (setq-local treesit-font-lock-feature-list
              '((comment string) (keyword definition) (type literal call)))
  (setq-local treesit-simple-indent-rules
              '((bird
                 ((node-is "}") parent-bol 0)
                 ((parent-is "block") parent-bol 4)
                 ((parent-is "channel_block") parent-bol 4)
                 ((parent-is "source_file") column-0 0))))
  (treesit-major-mode-setup))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.bird[236]?\\'" . bird-ts-mode))
;;;###autoload
(add-to-list 'auto-mode-alist '("/bird[236]?\\.conf\\'" . bird-ts-mode))

(defvar eglot-server-programs)
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((bird-ts-mode :language-id "bird2") . ("birdcc" "lsp" "--stdio"))))

(provide 'bird-ts-mode)
;;; bird-ts-mode.el ends here
