;;; config.el --- Personal Prelude settings  -*- lexical-binding: t; -*-
;;; Generated from prelude.org. Do not edit by hand.

(when (eq window-system 'ns)
  (setq ns-command-modifier 'control
        ns-option-modifier 'meta))

(defvar ih-font "InconsolataGo Nerd Font-22"
  "Default monospace font, as a NAME-SIZE string.")

(when (and (display-graphic-p)
           (find-font (font-spec :name ih-font)))
  (add-to-list 'default-frame-alist `(font . ,ih-font))
  (set-frame-font ih-font t t))

(setq frame-title-format
      '("Prelude Emacs — " (:eval (buffer-name))))

(defvar ih-scroll-lines 4
  "Lines scrolled per press by `ih-scroll-view-down' and `ih-scroll-view-up'.")

(defun ih-scroll-view-down ()
  "Scroll the window so text moves up, keeping point in place when possible."
  (interactive)
  (scroll-up-line ih-scroll-lines))

(defun ih-scroll-view-up ()
  "Scroll the window so text moves down, keeping point in place when possible."
  (interactive)
  (scroll-down-line ih-scroll-lines))

(dolist (key '("C-<down>" "s-<down>"))
  (global-set-key (kbd key) #'ih-scroll-view-down))
(dolist (key '("C-<up>" "s-<up>"))
  (global-set-key (kbd key) #'ih-scroll-view-up))

(unless noninteractive
  (require 'server)
  (setq server-name "prelude")
  (unless (server-running-p server-name)
    (server-start)))

(defun ih-escape ()
  "Cancel whatever is in progress, like C-g.
Deactivates an active region, aborts the minibuffer, or quits a
pending command."
  (interactive)
  (cond ((region-active-p) (deactivate-mark))
        ((minibufferp) (abort-minibuffers))
        (t (keyboard-quit))))

(when (display-graphic-p)
  (global-set-key (kbd "<escape>") #'ih-escape))

(use-package ghostel
  :ensure t
  :defer t
  :init
  (setq ghostel-module-directory (expand-file-name "~/.local/lib/ghostel-prelude/")
        ghostel-module-auto-install 'download))

(defun ih-terminal ()
  "Open a fresh local Ghostel terminal in the current window."
  (interactive)
  (let ((default-directory (if (file-remote-p default-directory)
                               (expand-file-name "~/")
                             default-directory)))
    (ghostel-new)))

(define-key prelude-mode-map (kbd "C-c t") #'ih-terminal)

(use-package perspective
  :ensure t
  :init
  (setq persp-mode-prefix-key (kbd "C-c TAB")
        persp-state-default-file
        (expand-file-name "perspectives.el" prelude-savefile-dir))
  (define-key prelude-mode-map (kbd "C-c TAB") nil)
  (persp-mode)
  :config
  (define-key perspective-map (kbd "TAB") #'persp-switch)
  ;; `C-x b' lists the current perspective's buffers. `b SPC' at the prompt
  ;; still reaches the full list.
  (with-eval-after-load 'consult
    (consult-customize consult-source-buffer :hidden t :default nil)
    (add-to-list 'consult-buffer-sources 'persp-consult-source))
  ;; `C-x C-b' lists the current perspective's buffers in ibuffer.
  ;; `C-u C-x C-b' lists all of them.
  (global-set-key (kbd "C-x C-b") #'persp-ibuffer)
  (add-hook 'kill-emacs-hook #'persp-state-save)
  (add-hook 'emacs-startup-hook
            (lambda ()
              (when (file-exists-p persp-state-default-file)
                (persp-state-load persp-state-default-file)))))

(use-package nerd-icons :ensure t)

(use-package doom-modeline
  :ensure t
  :init
  (setq doom-modeline-buffer-file-name-style 'buffer-name
        doom-modeline-buffer-encoding nil
        doom-modeline-minor-modes nil
        doom-modeline-percent-position '(-3 "%p")
        doom-modeline-total-line-number t
        doom-modeline-vcs-max-length 20
        persp-show-modestring nil)
  :config
  (doom-modeline-def-segment ih-persp
    "Current perspective.el name."
    (when (and (bound-and-true-p persp-mode) (fboundp 'persp-current-name))
      (concat " "
              (propertize (persp-current-name) 'face 'doom-modeline-persp-name)
              " ")))
  (doom-modeline-def-modeline 'main
    '(bar buffer-info ih-persp vcs)
    '(buffer-position buffer-size major-mode))
  (doom-modeline-mode 1))

;;; config.el ends here
