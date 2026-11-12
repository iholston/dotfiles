;;; config.el --- Personal Prelude settings  -*- lexical-binding: t; -*-
;;; Generated from prelude.org. Do not edit by hand.

(when (eq window-system 'ns)
  (setq ns-command-modifier 'control
        ns-option-modifier 'meta))

(setq frame-title-format
      '("Prelude Emacs — " (:eval (buffer-name))))

(unless noninteractive
  (require 'server)
  (setq server-name "prelude")
  (unless (server-running-p server-name)
    (server-start)))

;;; config.el ends here
