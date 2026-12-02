;;; config.el --- Personal Prelude settings  -*- lexical-binding: t; -*-
;;; Generated from prelude.org. Do not edit by hand.

(let ((font "InconsolataGo Nerd Font-22"))
  (when (find-font (font-spec :name font))
    (set-frame-font font t t)))

(setq persp-show-modestring nil)

(setq-default mode-line-format
              '("%e"
                " %*  "
                mode-line-buffer-identification
                "   "
                (:eval (when (bound-and-true-p persp-mode)
                         (persp-current-name)))
                "   "
                (vc-mode vc-mode)
                mode-line-format-right-align
                mode-name
                "  "))

(when (eq window-system 'ns)
  (setq ns-command-modifier 'control))

(setq dired-kill-when-opening-new-dired-buffer t)

(require 'server)

(unless noninteractive
  (setq server-name "prelude")
  (unless (server-running-p server-name)
    (server-start)))

(defvar ih-prelude-private-directory
  (file-name-as-directory
   (expand-file-name
    (or (getenv "PRELUDE_PRIVATE_CONFIG_DIR")
        "~/.config/prelude-private/")))
  "Directory containing private Prelude settings.")

(let ((config (expand-file-name "config.el" ih-prelude-private-directory)))
  (when (file-readable-p config)
    (load config nil 'nomessage)))

(defun ih-persp-buffer-candidate-p (buffer)
  "Return non-nil when BUFFER should appear in the personal switcher."
  (or (with-current-buffer buffer
        (derived-mode-p 'ghostel-mode))
      (not (string-match-p
            "\\`[[:space:]]*\\*.*\\*\\(?:<[0-9]+>\\)?\\'"
            (buffer-name buffer)))))

(defun ih-persp-buffer-candidates ()
  "Return ordinary and Ghostel buffers in the current perspective."
  (seq-filter #'ih-persp-buffer-candidate-p
              (persp-current-buffers)))

(defun ih-persp-switch-buffer ()
  "Switch to an ordinary or Ghostel buffer in the current perspective."
  (interactive)
  (unless (bound-and-true-p persp-mode)
    (user-error "Perspective mode is not active"))
  (let* ((buffers (ih-persp-buffer-candidates))
         (names (mapcar #'buffer-name buffers)))
    (unless names
      (user-error "No matching buffers in the current perspective"))
    (persp-switch-to-buffer*
     (funcall persp-interactive-completion-function
              "Perspective buffer: " names nil t))))

(defun ih-persp-cycle-buffer (step)
  "Move STEP positions through the personal perspective buffer list."
  (let* ((buffers (ih-persp-buffer-candidates))
         (count (length buffers)))
    (when (= count 0)
      (user-error "No matching buffers in the current perspective"))
    (let* ((current-index
            (seq-position buffers (current-buffer) #'eq))
           (target-index
            (if current-index
                (mod (+ current-index step) count)
              (if (> step 0) 0 (1- count)))))
      (switch-to-buffer (nth target-index buffers)))))

(defun ih-mode-line-cycle-buffer (event step)
  "In EVENT's window, move STEP positions through perspective buffers."
  (let ((window (posn-window (event-start event))))
    (when (window-live-p window)
      (with-selected-window window
        (ih-persp-cycle-buffer step)))))

(defun ih-mode-line-previous-buffer (event)
  "Switch EVENT's window to the previous filtered perspective buffer."
  (interactive "e")
  (ih-mode-line-cycle-buffer event -1))

(defun ih-mode-line-next-buffer (event)
  "Switch EVENT's window to the next filtered perspective buffer."
  (interactive "e")
  (ih-mode-line-cycle-buffer event 1))

(defun ih-persp-forget-current-buffer ()
  "Remove the current buffer from this perspective without killing it."
  (interactive)
  (unless (bound-and-true-p persp-mode)
    (user-error "Perspective mode is not active"))
  (let ((buffer (current-buffer))
        (buffer-name (buffer-name))
        (perspective-name (persp-current-name)))
    (unless (persp-is-current-buffer buffer)
      (user-error "Buffer is not part of the current perspective"))
    (when (<= (length (persp-current-buffer-names)) 1)
      (user-error "Cannot remove the perspective's final buffer"))
    (persp-forget-buffer buffer)
    (message "Removed %s from perspective %s"
             buffer-name perspective-name)))

(defvar-keymap ih-buffer-map
  :doc "Personal buffer commands.")

(keymap-set ih-buffer-map "b" #'ih-persp-switch-buffer)
(keymap-set ih-buffer-map "r" #'ih-persp-forget-current-buffer)
(keymap-set ih-buffer-map "k" #'kill-current-buffer)

(define-key prelude-mode-map (kbd "C-c b") ih-buffer-map)

(define-key mode-line-buffer-identification-keymap
  [mode-line mouse-1] #'ih-mode-line-previous-buffer)
(define-key mode-line-buffer-identification-keymap
  [mode-line mouse-3] #'ih-mode-line-next-buffer)
(define-key mode-line-buffer-identification-keymap
  [header-line mouse-1] #'ih-mode-line-previous-buffer)
(define-key mode-line-buffer-identification-keymap
  [header-line mouse-3] #'ih-mode-line-next-buffer)

(defun ih-window-unzoom ()
  "Restore the window layout saved by `ih-toggle-window-zoom'."
  (let ((configuration
         (frame-parameter nil 'ih-window-zoom-configuration)))
    (when configuration
      (set-frame-parameter nil 'ih-window-zoom-configuration nil)
      (when (window-configuration-p configuration)
        (set-window-configuration configuration))
      t)))

(defun ih-toggle-window-zoom ()
  "Toggle the selected window between full-frame and its previous layout."
  (interactive)
  (cond ((ih-window-unzoom)
         (message "Window layout restored"))
        ((one-window-p t)
         (user-error "The frame already has only one window"))
        (t
         (set-frame-parameter
          nil 'ih-window-zoom-configuration (current-window-configuration))
         (delete-other-windows)
         (message "Window zoomed"))))

(defvar-keymap ih-window-map
  :doc "Personal window commands.")

(keymap-set ih-window-map "h" #'windmove-left)
(keymap-set ih-window-map "j" #'windmove-down)
(keymap-set ih-window-map "k" #'windmove-up)
(keymap-set ih-window-map "l" #'windmove-right)
(keymap-set ih-window-map "z" #'ih-toggle-window-zoom)

(define-key prelude-mode-map (kbd "C-c w") ih-window-map)

(with-eval-after-load 'perspective
  (add-hook 'persp-before-switch-hook #'ih-window-unzoom))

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

(defun ih-escape-as-c-g ()
  "Run the command that C-g invokes in the current context."
  (interactive)
  (let ((command (key-binding (kbd "C-g"))))
    (unless (commandp command)
      (user-error "C-g is not bound to an interactive command"))
    (call-interactively command)))

(when (display-graphic-p)
  (keymap-global-set "<escape>" #'ih-escape-as-c-g))

(use-package ghostel
  :ensure t
  :defer t
  :init
  (setq ghostel-module-directory (expand-file-name "~/.local/lib/ghostel-prelude/")
        ghostel-module-auto-install 'download))

(defun ih-current-perspective-name ()
  "Return the current perspective name or a terminal fallback name."
  (if (and (bound-and-true-p persp-mode)
           (fboundp 'persp-current-name))
      (persp-current-name)
    "Terminal"))

(defun ih-next-perspective-terminal-name ()
  "Return an available perspective-based terminal buffer name."
  (let* ((base (ih-current-perspective-name))
         (candidate base)
         (number 2))
    (while (get-buffer candidate)
      (setq candidate (format "%s %d" base number)
            number (1+ number)))
    candidate))

(defun ih-terminal ()
  "Open a fresh, perspective-named Ghostel terminal in this window."
  (interactive)
  (let* ((name (ih-next-perspective-terminal-name))
         (default-directory (if (file-remote-p default-directory)
                                (expand-file-name "~/")
                              default-directory))
         (buffer (ghostel-new)))
    (with-current-buffer buffer
      (setq-local ghostel-buffer-name-function nil)
      (rename-buffer name))
    buffer))

(defvar-local ih-popup-terminal-perspective nil
  "Perspective that owns this popup terminal buffer.")

(defun ih-popup-terminal-buffer ()
  "Return this perspective's live popup terminal buffer, or nil."
  (let ((perspective (ih-current-perspective-name)))
    (seq-find
     (lambda (buffer)
       (with-current-buffer buffer
         (and (derived-mode-p 'ghostel-mode)
              (equal ih-popup-terminal-perspective perspective))))
     (if (bound-and-true-p persp-mode)
         (persp-current-buffers)
       (buffer-list)))))

(defun ih-popup-terminal-window (buffer)
  "Return BUFFER's popup side window in the selected frame, or nil."
  (seq-find
   (lambda (window)
     (and (eq (window-buffer window) buffer)
          (window-parameter window 'ih-popup-terminal)))
   (window-list nil 'no-minibuf)))

(defun ih-toggle-popup-terminal ()
  "Toggle this perspective's persistent terminal in a bottom side window."
  (interactive)
  (let* ((perspective (ih-current-perspective-name))
         (buffer (ih-popup-terminal-buffer))
         (window (and buffer (ih-popup-terminal-window buffer))))
    (if window
        (delete-window window)
      (unless buffer
        (setq buffer (save-window-excursion (ih-terminal)))
        (with-current-buffer buffer
          (setq-local ih-popup-terminal-perspective perspective)))
      (select-window
       (display-buffer-in-side-window
        buffer
        '((side . bottom)
          (slot . 0)
          (window-height . 0.30)
          (window-parameters . ((ih-popup-terminal . t)))))))))

(define-key prelude-mode-map (kbd "C-c t") #'ih-terminal)
(define-key prelude-mode-map (kbd "C-c T") #'ih-toggle-popup-terminal)

(eval-when-compile
  (require 'consult))

(defun ih-persp--set-order (names)
  "Make NAMES the current perspective order and return it."
  (let ((timestamp (float-time)))
    (dolist (name names)
      (let ((perspective (gethash name (perspectives-hash))))
        (when perspective
          (setf (persp-created-time perspective)
                (seconds-to-time timestamp))))
      (setq timestamp (1- timestamp))))
  names)

(defun ih-persp--move-name-to-position (name position)
  "Move perspective NAME to one-based POSITION and return the new order."
  (let* ((names (persp-names))
         (count (length names)))
    (unless (member name names)
      (user-error "No perspective named %s" name))
    (unless (and (integerp position) (<= 1 position count))
      (user-error "Position must be between 1 and %d" count))
    (let* ((without (delete name (copy-sequence names)))
           (index (1- position))
           (ordered (append (seq-take without index)
                            (list name)
                            (seq-drop without index))))
      (ih-persp--set-order ordered))))

(defun ih-persp-move-to-position (position)
  "Move the current perspective directly to one-based POSITION."
  (interactive
   (let* ((names (persp-names))
          (current (persp-current-name))
          (current-position
           (1+ (or (seq-position names current #'string=) 0))))
     (list (read-number
            (format "Move perspective '%s' to position (1-%d): "
                    current (length names))
            current-position))))
  (let ((name (persp-current-name)))
    (ih-persp--move-name-to-position name position)
    (when persp-state-default-file
      (persp-state-save persp-state-default-file))
    (force-mode-line-update t)
    (message "Moved '%s' to position %d" name position)))

(defun ih-persp-switch ()
  "Switch to a numbered perspective, or create one by name."
  (interactive)
  (let* ((names (persp-names))
         (index 0)
         (candidates
          (mapcar (lambda (name)
                    (setq index (1+ index))
                    (cons (format "[%d] %s" index name) name))
                  names))
         ;; Keep the displayed [1], [2], ... order stable instead of letting
         ;; Vertico reorder candidates by completion history.
         (vertico-sort-function nil)
         (choice
          (completing-read "Perspective (number, name, or new name): "
                           candidates nil nil))
         (name
          (cond ((cdr (assoc choice candidates)))
                ((string-match-p "\\`[1-9][0-9]*\\'" choice)
                 (or (nth (1- (string-to-number choice)) names)
                     (user-error "No perspective numbered %s" choice)))
                (t choice))))
    (when (string= name "")
      (user-error "Perspective name cannot be empty"))
    (let ((existing (member name names)))
      (persp-switch name)
      (unless existing
        (ih-persp--move-name-to-position name (length (persp-names)))))))

(use-package perspective
  :ensure t
  :init
  (setq persp-mode-prefix-key (kbd "C-c TAB")
        ;; `created' is repurposed as the explicit, persisted number order.
        persp-sort 'created
        persp-state-default-file
        (expand-file-name "perspectives.el" prelude-savefile-dir))
  (define-key prelude-mode-map (kbd "C-c TAB") nil)
  (persp-mode)
  :config
  (define-key perspective-map (kbd "TAB") #'ih-persp-switch)
  (define-key perspective-map (kbd "s") #'ih-persp-switch)
  (define-key perspective-map (kbd "M") #'ih-persp-move-to-position)
  (define-key prelude-mode-map (kbd "C-c SPC") #'ih-persp-switch)
  ;; `C-x b' lists the current perspective's buffers. `b SPC' at the prompt
  ;; still reaches the full list.
  (with-eval-after-load 'consult
    (defvar consult-source-buffer)
    (defvar consult-buffer-sources)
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
