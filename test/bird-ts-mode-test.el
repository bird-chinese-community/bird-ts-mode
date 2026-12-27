;;; bird-ts-mode-test.el --- BIRD mode tests -*- lexical-binding: t; -*-

(require 'ert)
(require 'bird-ts-mode)

(ert-deftest bird-ts-mode-filenames ()
  (dolist (file '("bird.conf" "bird2.conf" "bird3.conf" "bird6.conf"
                  "site.bird" "site.bird2" "site.bird3" "site.bird6"))
    (with-temp-buffer
      (setq buffer-file-name (expand-file-name file))
      (set-auto-mode)
      (should (eq major-mode 'bird-ts-mode))))
  (dolist (file '("nginx.conf" "bluebird.conf" "bird4.conf"))
    (with-temp-buffer
      (setq buffer-file-name (expand-file-name file))
      (set-auto-mode)
      (should-not (eq major-mode 'bird-ts-mode)))))

(ert-deftest bird-ts-mode-font-lock ()
  (with-temp-buffer
    (insert "# Transit\nrouter id 192.0.2.1;\nprotocol bgp uplink { ipv6 { import all; }; }\n")
    (bird-ts-mode)
    (font-lock-ensure)
    (should-not (treesit-node-check (treesit-buffer-root-node 'bird) 'has-error))
    (goto-char (point-min))
    (dolist (pair '(("Transit" . font-lock-comment-face)
                    ("router" . font-lock-keyword-face)
                    ("192.0.2.1" . font-lock-number-face)
                    ("bgp" . font-lock-type-face)
                    ("uplink" . font-lock-variable-name-face)
                    ("import" . font-lock-keyword-face)))
      (search-forward (car pair))
      (should (eq (get-text-property (1- (point)) 'face) (cdr pair))))))

(ert-deftest bird-ts-mode-indent ()
  (with-temp-buffer
    (insert "protocol bgp demo {\nipv4 {\nimport all;\n};\n}\n")
    (bird-ts-mode)
    (indent-region (point-min) (point-max))
    (should (equal (buffer-string)
                   "protocol bgp demo {\n    ipv4 {\n        import all;\n    };\n}\n"))))

;;; bird-ts-mode-test.el ends here
