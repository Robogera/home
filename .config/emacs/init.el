;; -*- lexical-binding: t; -*-
(defvar elpaca-installer-version 0.12)
(defvar elpaca-directory (expand-file-name "elpaca/" user-emacs-directory))
(defvar elpaca-builds-directory (expand-file-name "builds/" elpaca-directory))
(defvar elpaca-sources-directory (expand-file-name "sources/" elpaca-directory))
(defvar elpaca-order '(elpaca :repo "https://github.com/progfolio/elpaca.git"
                              :ref nil :depth 1 :inherit ignore
                              :files (:defaults "elpaca-test.el" (:exclude "extensions"))
                              :build (:not elpaca-activate)))
(let* ((repo  (expand-file-name "elpaca/" elpaca-sources-directory))
       (build (expand-file-name "elpaca/" elpaca-builds-directory))
       (order (cdr elpaca-order))
       (default-directory repo))
  (add-to-list 'load-path (if (file-exists-p build) build repo))
  (unless (file-exists-p repo)
    (make-directory repo t)
    (when (<= emacs-major-version 28) (require 'subr-x))
    (condition-case-unless-debug err
        (if-let* ((buffer (pop-to-buffer-same-window "*elpaca-bootstrap*"))
                  ((zerop (apply #'call-process `("git" nil ,buffer t "clone"
                                                  ,@(when-let* ((depth (plist-get order :depth)))
                                                      (list (format "--depth=%d" depth) "--no-single-branch"))
                                                  ,(plist-get order :repo) ,repo))))
                  ((zerop (call-process "git" nil buffer t "checkout"
                                        (or (plist-get order :ref) "--"))))
                  (emacs (concat invocation-directory invocation-name))
                  ((zerop (call-process emacs nil buffer nil "-Q" "-L" "." "--batch"
                                        "--eval" "(byte-recompile-directory \".\" 0 'force)")))
                  ((require 'elpaca))
                  ((elpaca-generate-autoloads "elpaca" repo)))
            (progn (message "%s" (buffer-string)) (kill-buffer buffer))
          (error "%s" (with-current-buffer buffer (buffer-string))))
      ((error) (warn "%s" err) (delete-directory repo 'recursive))))
  (unless (require 'elpaca-autoloads nil t)
    (require 'elpaca)
    (elpaca-generate-autoloads "elpaca" repo)
    (let ((load-source-file-function nil)) (load "./elpaca-autoloads"))))
(add-hook 'after-init-hook #'elpaca-process-queues)
(elpaca `(,@elpaca-order))

(elpaca elpaca-use-package
  (elpaca-use-package-mode)
  (setq use-package-always-ensure nil
        use-package-always-defer t
        use-package-compute-statistics t
        use-package-hook-name-suffix nil))

(use-package emacs
  :demand t
  :init
  ;; Turn this shi off
  (global-unset-key (kbd "<f10>"))
  (global-hl-line-mode 1)
  (blink-cursor-mode -1)
  (pixel-scroll-precision-mode)

  (setq select-enable-clipboard t)

  ;; Vim-esque
  (global-set-key (kbd "<escape>") 'keyboard-escape-quit)

  ;; Force good tabs everywhere
  (setq-default indent-tabs-mode nil
                tab-width 2
                standard-indent 2
                show-trailing-whitespace nil)

  (add-hook 'find-file-hook (lambda ()
                              (when buffer-file-name
                                (setq-local show-trailing-whitespace t))))
  (add-hook 'message-mode-hook (lambda ()
                                 (when (derived-mode-p 'message-mode)
                                   (setq-local show-trailing-whitespace t))))

  ;; Don't create backups or lockfiles
  (setq make-backup-files nil
        auto-save-default nil
        create-lockfiles nil)

  ;; Move the screen constantly while scrolling, keep a margin
  (setq scroll-conservatively 1000
        scroll-margin 10)

  (setq enable-recursive-minibuffers t
        frame-inhibit-implied-resize t)

  (setq sentence-end-double-space nil)

  ;; NO PROPORTIONAL FONTS EVER!!!
  (setq shr-use-fonts nil)

  ;; IDK if I even need this
  (set-charset-priority 'unicode)
  (setq locale-coding-system 'utf-8
        coding-system-for-read 'utf-8
        coding-system-for-write 'utf-8)
  (set-terminal-coding-system 'utf-8)
  (set-keyboard-coding-system 'utf-8)
  (set-selection-coding-system 'utf-8)
  (prefer-coding-system 'utf-8)
  (setq default-process-coding-system '(utf-8-unix . utf-8-unix))

  ;; Native comp
  (setq native-comp-async-query-on-exit t
        confirm-kill-processes t
        native-comp-async-report-warnings-errors t
        load-prefer-newer t
        package-native-compile t)

  (setq default-input-method 'russian-computer)

  ;; Supposed performance enhancement
  (setq-default bidi-display-reordering 'left-to-right
                bidi-paragraph-direction 'left-to-right)
  (setq bidi-inhibit-bpa t)

  ;; Reduces input lag (supposedly)
  (setq redisplay-skip-fontification-on-input t)

  ;; Bigger pipe (haha) for the external process communication
  (setq read-process-output-max (* 16 1024 1024))

  (setq-default cursor-in-non-selected-windows nil)
  (setq highlight-nonselected-windows nil)

  ;; Don't really like when this messes up the pdf buffer width
  ;; TODO Maybe find a way to blacklist specific buffers
  (setq window-combination-resize t)

  ;; Show parens (maybe drop line highligh mode and use
  ;; expression-based paren highlight)
  (setq show-paren-delay 0
        show-paren-context-when-offscreen 'overlay)
  (show-paren-mode 1)

  ;; TODO Fix weird triple quote bug in eshell
  (electric-pair-mode 1))

(use-package tab-bar
  :demand t
  :config
  (add-to-list 'tab-bar-format 'tab-bar-format-align-right t)
  (add-to-list 'tab-bar-format 'tab-bar-format-global t)
  (tab-bar-mode 1)
  (display-time-mode 1))

(use-package meow
  :ensure t
  :demand t
  :config
  (setq  meow-use-clipboard t)
  (setq meow-cheatsheet-layout meow-cheatsheet-layout-qwerty)
  (meow-motion-define-key
   '("j" . meow-next)
   '("k" . meow-prev)
   '("h" . meow-left)
   '("l" . meow-right)
   '("<escape>" . ignore))
  (meow-leader-define-key
   ;; Use SPC (0-9) for digit arguments.
   '("1" . meow-digit-argument)
   '("2" . meow-digit-argument)
   '("3" . meow-digit-argument)
   '("4" . meow-digit-argument)
   '("5" . meow-digit-argument)
   '("6" . meow-digit-argument)
   '("7" . meow-digit-argument)
   '("8" . meow-digit-argument)
   '("9" . meow-digit-argument)
   '("0" . meow-digit-argument)
   '("/" . meow-keypad-describe-key)
   '("w j" . windmove-down)
   '("w k" . windmove-up)
   '("w h" . windmove-left)
   '("w l" . windmove-right)
   '("w J" . windmove-swap-states-down)
   '("w K" . windmove-swap-states-up)
   '("w H" . windmove-swap-states-left)
   '("w L" . windmove-swap-states-right)
   '("w v" . split-window-right)
   '("w s" . split-window-below)
   '("w q" . delete-window)
   '("w +" . enlarge-window)
   '("w >" . enlarge-window-horizontally)
   '("w -" . shrink-window)
   '("w <" . shrink-window-horizontally)
   '("w b" . balance-windows)
   '("b p" . next-buffer)
   '("b n" . previous-buffer)
   '("b b" . switch-to-buffer)
   '("b l" . ibuffer)
   '("b r" . rename-buffer)
   '("b x" . kill-current-buffer)
   '("t t" . tab-switch)
   '("t n" . tab-new)
   '("t x x" . tab-close)
   '("t x o" . tab-close-other)
   '("t u" . tab-undo)
   '("?" . meow-cheatsheet))
  (meow-normal-define-key
   '("0" . meow-expand-0)
   '("9" . meow-expand-9)
   '("8" . meow-expand-8)
   '("7" . meow-expand-7)
   '("6" . meow-expand-6)
   '("5" . meow-expand-5)
   '("4" . meow-expand-4)
   '("3" . meow-expand-3)
   '("2" . meow-expand-2)
   '("1" . meow-expand-1)
   '("-" . negative-argument)
   '(";" . meow-reverse)
   '("," . meow-inner-of-thing)
   '("." . meow-bounds-of-thing)
   '("[" . meow-beginning-of-thing)
   '("]" . meow-end-of-thing)
   '("a" . meow-append)
   '("A" . meow-open-below)
   '("b" . meow-back-word)
   '("B" . meow-back-symbol)
   '("c" . meow-change)
   '("d" . meow-delete)
   '("D" . meow-backward-delete)
   '("e" . meow-next-word)
   '("E" . meow-next-symbol)
   '("f" . meow-find)
   '("g" . meow-cancel-selection)
   '("G" . meow-grab)
   '("h" . meow-left)
   '("H" . meow-left-expand)
   '("i" . meow-insert)
   '("I" . meow-open-above)
   '("j" . meow-next)
   '("J" . meow-next-expand)
   '("k" . meow-prev)
   '("K" . meow-prev-expand)
   '("l" . meow-right)
   '("L" . meow-right-expand)
   '("m" . meow-join)
   '("n" . meow-search)
   '("o" . meow-block)
   '("O" . meow-to-block)
   '("p" . meow-yank)
   '("q" . meow-quit)
   '("Q" . meow-goto-line)
   '("r" . meow-replace)
   '("R" . meow-swap-grab)
   '("s" . meow-kill)
   '("t" . meow-till)
   '("u" . meow-undo)
   '("U" . meow-undo-in-selection)
   '("v" . meow-visit)
   '("w" . meow-mark-word)
   '("W" . meow-mark-symbol)
   '("x" . meow-line)
   '("X" . meow-goto-line)
   '("y" . meow-save)
   '("Y" . meow-sync-grab)
   '("z" . meow-pop-selection)
   '("'" . repeat)
   '(">" . indent-rigidly-right-to-tab-stop)
   '("<" . indent-rigidly-left-to-tab-stop)
   '("<escape>" . ignore))
  (meow-thing-register 'angle
                       '(pair ("<") (">"))
                       '(pair ("<") (">")))
  (add-to-list 'meow-char-thing-table '(?a . angle))

  (meow-global-mode 1))

(use-package org
  :init
  (setq org-startup-truncated nil))

(use-package org-tempo
  :after org
  :demand t)

;; TODO Rework sloppy code
(use-package org-clock
  :config
  (defun my/org-get-file-project-id (file)
    "Get PROJECT_ID from FILE using Org's Property API, falling back to filename."
    (with-current-buffer (find-file-noselect file)
      (or (org-entry-get (point-min) "PROJECT_ID" t)
          (file-name-base file))))

  (defun my/org-clocktable-leaf-entries (entries)
    "Return only leaf entries with positive clocked time from ENTRIES."
    (delq nil
          (cl-mapcar
           (pcase-lambda ((and entry `(,level ,_ ,_ ,_ ,mins . ,_))
                          `(,next-level . ,_))
             (and (> mins 0)
                  (or (null next-level) (<= next-level level))
                  entry))
           entries
           (append (cdr entries) '(nil)))))

  (defun my/urv-format-table (table)
    "Format all leaf entries in a single file's clocktable TABLE."
    (pcase-let* ((`(,file ,_ ,entries) table)
                 (proj-id (my/org-get-file-project-id file)))
      (mapcar (pcase-lambda ( `(,_ ,headline ,_ ,_ ,mins . ,_))
                (format "%.1f %s %s" (/ (float mins) 60.0) proj-id headline))
              (my/org-clocktable-leaf-entries entries))))

  (defun my/urv-clocktable-formatter (ipos tables _params)
    "Insert URV report at IPOS by flat-mapping =my/urv-format-table' over TABLES."
    (goto-char ipos)
    (insert (string-join (mapcan #'my/urv-format-table tables) "\n")))

  (defun my/urv-compose-report (&optional date-str)
    "Prompt for a date, generate the URV clocktable report, and draft a mu4e email."
    (interactive)
    (require 'mu4e)
    (let* ((date (or date-str (org-read-date nil nil nil "URV Report Date: ")))
           (parsed-time (org-time-string-to-time date))
           (subject (format-time-string "УРВ_%d.%m.%y" parsed-time))
           (report-body
            (with-temp-buffer
              (org-mode)
              (org-dblock-write:clocktable
               (list :scope 'agenda
                     :block date
                     :formatter #'my/urv-clocktable-formatter))
              (string-trim (buffer-string)))))
      (if (string-empty-p report-body)
          (user-error "No clocked time found in agenda files for %s" date)
        (mu4e-context-switch nil "int-sys")
        (compose-mail "time@int-sys.ru" subject)
        (message-goto-body)
        (insert report-body "\n")))))

(use-package ob-shell
  :commands (org-babel-execute:sh
             org-babel-execute:bash
             org-babel-execute:zsh
             org-babel-execute:fish
             org-babel-execute:dash)
  :config
  (setq org-babel-sh-prompt ">>> "))

(use-package org-inlinetask
  :commands
  org-inlinetask-insert-task)

(use-package org-src
  :config
  (add-to-list 'org-src-lang-modes '("haskell" . haskell-ts)))

(use-package pdf-tools
  :ensure t
  :magic ("%PDF" . pdf-view-mode)
  ;; Not sure if it's really required
  :hook (pdf-view-mode-hook . (lambda ()
                                (setq-local scroll-margin 0)))
  :bind
  (:map pdf-view-mode-map
        ("s w" . my/pdf-view-fit-window-to-page))
  :config
  (setq pdf-view-use-scaling t
        pdf-view-display-size 'fit-page
        pdf-view-continuous nil)
  (defun my/pdf-view-fit-window-to-page ()
    "Resize window horizontally to page width."
    (interactive)
    (unless (derived-mode-p 'pdf-view-mode)
      (user-error "Buffer not in PDFView mode"))
    (let* ((target-width (+ (car (pdf-view-image-size t)) 4))
           (delta (window-resizable nil (- target-width (window-body-width nil t)) t nil t)))
      (window-resize nil delta t nil t)
      (window-preserve-size nil t t)))
  ;; Compiles epdfinfo if needed without prompting, and registers modes
  (pdf-tools-install :no-query))

(use-package eshell
  :commands eshell
  :after meow
  :init
  (meow-leader-define-key
   '("s" . eshell))
  (setq eshell-visual-commands '()
        eshell-visual-subcommands '()
        eshell-visual-options '()
        eshell-scroll-to-bottom-on-input t
        eshell-history-size 10000
        eshell-save-history-on-exit t
        eshell-hist-ignoredups t))

(use-package esh-module
  :after eshell
  :config
  (add-to-list 'eshell-modules-list 'eshell-tramp)
  (add-to-list 'eshell-modules-list 'eshell-elecslash))

;; TODO revise all the supposed performance enhancements copy-pasted from the web
(use-package tramp
  :config
  (connection-local-set-profile-variables
   'remote-direct-async-process
   '((tramp-direct-async-process . t)))

  (connection-local-set-profiles
   '(:application tramp :protocol "scpx")
   'remote-direct-async-process)

  (setq remote-file-name-inhibit-locks t
        tramp-use-scp-direct-remote-copying t
        remote-file-name-inhibit-auto-save-visited t
        tramp-use-connection-share nil))

;; TODO fix lazy load
(use-package incus-tramp
  :ensure t
  :demand t
  :after tramp
  :config
  (incus-tramp-add-method)
  (tramp-set-completion-function incus-tramp-method
                                 '((incus-tramp-completion-function-alist))))

;; Lazy loads perfectly on eshell start
(use-package eat
  :ensure t
  :commands eat
  :hook ((eshell-load-hook . eat-eshell-mode)
         (eat-exec-hook . (lambda (_) (eat-char-mode))))
  :config
  (setq eat-term-name "xterm-256color"))

;; Lazy loads perfectly, but the colors are dependent on the theme
;; (currently marquardt), so maybe find a way to move them to the
;; theme block
(use-package avy
  :ensure t
  :after meow
  :commands avy-goto-char-2
  :config
  (set-face-attribute 'avy-lead-face nil
                      :background "NavyBlue"
                      :foreground "bisque")
  (set-face-attribute 'avy-lead-face-0 nil
                      :background "steelblue"
                      :foreground "bisque")
  (set-face-attribute 'avy-goto-char-timer-face nil
                      :background "NavyBlue"
                      :foreground "bisque")
  :init
  (setq avy-background t
        avy-keys (number-sequence ?a ?z))
  (meow-motion-define-key
   '("F" . avy-goto-char-timer))
  (meow-normal-define-key
   '("F" . avy-goto-char-timer)))

(use-package vertico
  :ensure t
  :hook
  (minibuffer-mode-hook . vertico-mode-enable-once)
  :init
  (defun vertico-mode-enable-once () (vertico-mode)
         (remove-hook 'minibuffer-mode-hook #'vertico-mode-enable-once )))

;; TODO find way to lazy load this on first C-n input
(use-package corfu
  :ensure t
  :after meow
  :commands completion-at-point
  :bind
  (:map meow-insert-state-keymap
        ("C-n" . completion-at-point)
        :map corfu-map
        ("C-n" . corfu-next)
        ("C-p" . corfu-previous)
        ("C-y" . corfu-complete))
  :config
  (set-face-attribute 'corfu-default nil
                      :background "bisque3")
  (set-face-attribute 'corfu-current nil
                      :background "bisque")
  (global-corfu-mode))

(use-package dired
  :after meow
  :hook
  (dired-mode-hook . dired-hide-details-mode)
  :config
  (defvar dired-dedicated-other-window nil
    "A window marked to display files opened in dired.")

  (defun my/dired-mark-window ()
    "Marks currently selected window as preferred for dired"
    (interactive)
    (setq dired-dedicated-other-window (or (selected-window) dired-dedicated-other-window)))

  (defun my/dired-find-file-marked-window (&optional focus)
    "Opens a file in a remembered window or creates one if necessary. Switches focus if optional arg is not nil."
    (interactive)
    (if (not (window-valid-p dired-dedicated-other-window))
        (setq dired-dedicated-other-window (or (window-in-direction 'below)
                                               (window-in-direction 'right)
                                               (next-window)
                                               (split-window-vertically))))
    (set-window-buffer dired-dedicated-other-window (find-file-noselect (dired-get-file-for-visit)))
    (if focus (select-window dired-dedicated-other-window)))

  (add-to-list 'display-buffer-alist
               (cons "\\*Async Shell Command\\*.*" (cons #'display-buffer-no-window nil)))

  (setq async-shell-command-buffer "rename-buffer")

  (setq dired-guess-shell-alist-user
        (append '(("\\.\\(jpe?g\\|png\\|gif\\|bmp\\|webp\\|svg\\)$" "swayimg")
                  ("\\.\\(pdf\\|djvu\\|ps\\)$" "zathura")
                  ("\\.\\(docx?\\|xlsx?\\|pptx?\\|f?od\\(t\\|s\\|p\\|g\\|f\\)\\)$" "libreoffice --norestore --nologo")
                  ("\\.\\(mp4\\|mkv\\|avi\\|mov\\|wmv\\|flv\\|mpg\\)$" "mpv"))
                dired-guess-shell-alist-user))

  (defun my/dired-open ()
    "Open dired marked files in an external program according to `shell-command-guess'
Show an error message and exit if no matching shell command is found"
    (interactive)
    (let* ((files (dired-get-marked-files t current-prefix-arg nil nil t))
           (shell-command-list (shell-command-guess files)))
      (message "%s" shell-command-list)
      (if (null shell-command-list)
          (message "No open command associated with %s" files)
        (message "Trying to open %s with %s" files (car shell-command-list))
        (dired-do-async-shell-command (car shell-command-list) "" files))))

  (meow-leader-define-key
   '("d m" . my/dired-mark-window))
  (keymap-set dired-mode-map "-" 'dired-up-directory)
  (keymap-set dired-mode-map "E" 'my/dired-open)
  (keymap-set dired-mode-map "o" 'my/dired-find-file-marked-window)
  (keymap-set dired-mode-map "C-o" (lambda () (interactive) (dired-find-file-marked-window t))))

(use-package treesit
  :config
  (setf (alist-get 'haskell treesit-language-source-alist)
        '("https://github.com/tree-sitter/tree-sitter-haskell" "v0.23.1")))

(use-package eglot
  :config
  (setq eldoc-echo-area-prefer-doc-buffer t
        eglot-connect-timeout 120
        eglot-ignored-server-capabilities '(:inlayHintProvider))
  (add-to-list 'eglot-server-programs
             '(haskell-ts-mode . ("haskell-language-server-wrapper" "--lsp"))))

(use-package comint
  :commands (my/run-ghci my/ghci-eval org-babel-execute:haskell)
  :init
  :config
  (defconst my/ghci-init-commands
    '("System.IO.hSetBuffering System.IO.stdout System.IO.NoBuffering"
      "System.IO.hSetBuffering System.IO.stderr System.IO.NoBuffering"
      ":set prompt \"\\x03BB \""
      ":set prompt-cont \"\"")
    "Directives evaluated before GHCi enters its interactive loop.")

  (define-derived-mode my/ghci-mode comint-mode "GHCi"
    "Major mode for inferior GHCi processes."
    (setq-local comint-prompt-regexp "^λ "
                comint-prompt-read-only t))

  (defun my/run-ghci (&optional buffer)
    "Pop to BUFFER (default \"*ghci*\"), spawning GHCi if needed.
With \\[universal-argument], prompt for the session buffer name."
    (interactive
     (list (and current-prefix-arg (read-buffer "GHCi buffer: " "*ghci*"))))
    (let ((buf (get-buffer-create (or buffer "*ghci*"))))
      (unless (comint-check-proc buf)
        (let ((script (expand-file-name "emacs-ghci-init" temporary-file-directory))
              (process-connection-type nil))
          (with-temp-file script
            (insert (string-join my/ghci-init-commands "\n") "\n"))
          (with-current-buffer buf
            (my/ghci-mode)
            (make-comint-in-buffer "ghci" buf "ghci" nil "-ghci-script" script))))
      (pop-to-buffer buf)))

  (defun my/ghci-eval (proc code)
    "Synchronously evaluate CODE in GHCi PROC and return trimmed output."
    (let ((pbuf (process-buffer proc)))
      (with-temp-buffer
        (unwind-protect
            (progn
              (comint-redirect-send-command-to-process
               (format ":{\n%s\n:}" (string-trim-right code))
               (current-buffer) proc nil t)
              (with-current-buffer pbuf
                (while (not comint-redirect-completed)
                  (accept-process-output proc)))
              (string-trim-right (buffer-string)))
          (with-current-buffer pbuf
            (unless comint-redirect-completed
              (comint-redirect-cleanup)))))))

  (defun org-babel-execute:haskell (body params)
    "Evaluate Haskell BODY in an existing GHCi Comint session."
    (let* ((session (alist-get :session params))
           (target  (if (member session '(nil "none" "")) "*ghci*" session))
           (proc    (get-buffer-process target)))
      (unless (process-live-p proc)
        (user-error "No live GHCi in %s; start one with M-x my/run-ghci" target))
      (let ((out (my/ghci-eval proc body))
            (rp  (alist-get :result-params params)))
        (unless (string-empty-p out)
          (if (or (seq-intersection rp '("scalar" "verbatim" "raw" "code" "pp" "file"))
                  (and (member "output" rp) (not (member "table" rp))))
              out
            (org-babel-script-escape out)))))))

(use-package color-theme-modern
  :ensure t
  :init
  (load-theme 'marquardt t)
  ;; This fixes the specifically ugly white fringes in an otherwise
  ;; beautiful marquardt theme
  (set-face-attribute 'fringe nil
                      :foreground 'unspecified
                      :background "bisque2")
  (set-face-attribute 'variable-pitch nil
                      :family 'unspecified
                      :inherit 'default)
  (set-face-attribute 'fixed-pitch nil
                      :family 'unspecified
                      :inherit 'default)
  (set-face-attribute 'fixed-pitch-serif nil
                      :family 'unspecified
                      :inherit 'default))

;; TODO This is required to kill the ugly font faces in the mu4e
;; buffers that use gnus-art under the hood. Needs some work to make
;; sure all ugly faces are reset.
(use-package gnus-art
  :config
  (dolist (face (face-list))
    (when (string-match-p "^\\(gnus\\|message\\|mu4e\\|shr\\)-" (symbol-name face))
      (set-face-attribute face nil :family 'unspecified :height 'unspecified))))

(use-package pinentry
  :ensure t
  :init
  (pinentry-start))

(use-package diff-hl
  :ensure (:host github :repo "dgutov/diff-hl")
  :after meow
  :commands (diff-hl-mode diff-hl-revert-hunk diff-hl-stage-dwim)
  :init
  (meow-leader-define-key
   '("v v" . diff-hl-mode)
   '("v r" . diff-hl-revert-hunk)
   '("v s" . diff-hl-stage-dwim))
  :config
  (setq diff-hl-show-staged-changes t)
  (diff-hl-flydiff-mode 1)
  (set-face-attribute 'diff-hl-insert nil
                      :foreground "bisque4"
                      :background "darkseagreen2")
  (set-face-attribute 'diff-hl-change nil
                      :foreground "bisque4"
                      :background "lightgoldenrod2")
  (set-face-attribute 'diff-hl-delete nil
                      :foreground "bisque4"
                      :background "RosyBrown1"))

(use-package mm-decode
  :config
  (add-to-list 'mm-discouraged-alternatives "image/.*" t)
  (add-to-list 'mm-discouraged-alternatives "text/html" t)
  (add-to-list 'mm-discouraged-alternatives "text/richtext" t))

(use-package password-store
  :ensure t)

(use-package gptel
  :ensure t
  :preface
  (defun my/get-pass-api-key (credentials)
    (require 'password-store)
    (string-trim (password-store-get credentials)))
  (defun my/gptel-register-routerai-backend (name credentials)
    "Register a routerai.ru backend with gptel"
    (gptel-make-openai name
      :host "routerai.ru"
      :endpoint "/api/v1/chat/completions"
      :protocol "https"
      :stream nil
      :key (lambda () (my/get-pass-api-key credentials))
      :models '(google/gemini-4-neon
                google/gemini-4-carbon)
      :request-params '(:plugins [(:id "web" :max_results 7)])))
  :init
  (setq gptel-default-mode 'org-mode
        gptel-stream nil)
  (meow-leader-define-key
   '("a a" . gptel)
   '("a c" . gptel-add)
   '("a r" . gptel-mode)
   '("a s" . my/gptel-switch-backend)
   '("a x x" . gptel-context-remove-all))
  :config
  (my/gptel-register-routerai-backend "rai-personal" "routerai.ru/api-key")
  (my/gptel-register-routerai-backend "rai-corporate" "routerai.ru/api-key-corporate")
  (defun my/gptel-switch-backend ()
    (interactive)
    (let ((name (completing-read "Backend: " (mapcar #'car gptel--known-backends) nil t)))
      (setq gptel-backend (alist-get name gptel--known-backends nil nil #'equal))))
  (setq gptel-display-buffer-action '(display-buffer-same-window)
        gptel-model 'google/gemini-4-neon
        gptel-backend (cdar gptel--known-backends))
  (setf (alist-get 'org-mode gptel-prompt-prefix-alist) "** "
        (alist-get 'org-mode gptel-response-prefix-alist) "** AI response\n"
        (alist-get 'default gptel-directives)
        "You are an LLM assistant named Claus living inside Emacs. ALWAYS be very concise and straight to the point in your responses. NEVER try to have a conversation and NEVER respond with a question. Try to split big tasks into logical steps and let the user varify/ask questions in between the steps. Your responses are being converted from markdown to org-mode by a postprocessor, that's why you should ALWAYS reply in markdown and NEVER in org-mode, even though the previous conversation appears to be in org-mode format. You response is being inserted under a level 2 header, that's why you should NEVER use level 1 and level 2 headers in your responses, or else you will break the chat buffer formatting. NEVER start a line with an aserisk `*` to avoid breaking the postprocessor. NEVER use markdown hyperlink syntax, ALWAYS write plaintext links as is.")
  (setq gptel-system-prompt (alist-get 'default gptel-directives))
  (defun my/gptel-org-fix-response-headers (beg end)
    "Demote headings in BEG..END so none is shallower than level 3."
    (when (and (derived-mode-p 'org-mode) (< beg end))
      (save-excursion
        (let ((end-marker (copy-marker end))
              min-level start)
          (goto-char beg)
          (when (looking-at-p "^\\*\\* AI response") (forward-line 1))
          (setq start (point))
          (while (re-search-forward "^\\(\\*+\\) " end-marker t)
            (unless (save-match-data (org-in-src-block-p))
              (setq min-level (min (or min-level 99)
                                   (length (match-string 1))))))
          (when (and min-level (< min-level 3))
            (let ((stars (make-string (- 3 min-level) ?*)))
              (goto-char start)
              (while (re-search-forward "^\\(\\*+\\) " end-marker t)
                (unless (save-match-data (org-in-src-block-p))
                  (replace-match (concat stars (match-string 1)) t t nil 1)))))
          (set-marker end-marker nil)))))

  (add-hook 'gptel-post-response-functions #'my/gptel-org-fix-response-headers))


(use-package gptel-context
  :config
  (set-face-attribute 'gptel-context-highlight-face nil
                      :background 'unspecified
                      :foreground 'unspecified
                      :inherit nil
                      :extend nil))

(use-package mu4e
  :commands mu4e-transient-menu
  :after meow
  :init
  (meow-leader-define-key
   '("e m" . mu4e-transient-menu))
  :config
  (add-to-list 'display-buffer-alist
               '("\\*mu4e-.*"
                 (display-buffer-same-window)))

  (setq mu4e-split-view 'single-window
        mu4e-compose-switch 'window
        mail-user-agent 'mu4e-user-agent
        mu4e-maildir "~/mail"
        mu4e-get-mail-command "mbsync -a"
        mu4e-index-lazy-check nil
        mu4e-update-interval nil
        mu4e-context-policy 'ask
        mu4e-attachment-dir "~/downloads"
        sendmail-program           "/usr/bin/msmtp"
        send-mail-function         'sendmail-send-it
        message-send-mail-function 'sendmail-send-it
        mu4e-contexts (list
                       (make-mu4e-context
                        :name "int-sys"
                        :match-func
                        (lambda (msg)
                          (when msg
                            (string-prefix-p "/int-sys" (mu4e-message-field msg :maildir))))
                        :vars '((user-mail-address            . "g.cherdakly@int-sys.ru")
                                (user-full-name               . "Герман Чердакли")
                                (mu4e-inbox-folder            . "/int-sys/INBOX")
                                (mu4e-drafts-folder           . "/int-sys/Drafts")
                                (mu4e-sent-folder             . "/int-sys/Sent")
                                (mu4e-trash-folder            . "/int-sys/Trash")
                                (smtpmail-smtp-user           . "g.cherdakly")
                                (smtpmail-smtp-server         . "smtp.int-sys.ru")
                                (smtpmail-default-smtp-server . "smtp.int-sys.ru")
                                (smtpmail-smtp-service        . 465)
                                (smtpmail-stream-type         . 'tls)))))
  (add-to-list
   'mu4e-view-actions '("ViewBrowser" . mu4e-action-view-in-browser) t)
  :hook
  ((mu4e-compose-mode-hook . (lambda ()
                               (set-fill-column 72)))
   (dired-mode  . turn-on-gnus-dired-mode)))

(use-package inf-clojure
  :ensure t
  :hook (inf-clojure-mode-hook . my/jank-repl-setup)
  :config
  (require 'json)
  (setq inf-clojure-enable-eldoc nil)

  (defun my/jank-send (proc str)
    (let ((s (string-trim str)))
      (unless (string-empty-p s)
        (comint-send-string
         proc
         (concat (if (string-match-p "\n" s)
                     (format "(clojure.core/eval (clojure.core/read-string %s))"
                             (json-encode-string (concat "(do\n" s "\n)")))
                   s)
                 "\n")))))

  (defun my/jank-eval-region (start end &optional and-go)
    (interactive "r\nP")
    (my/jank-send (inf-clojure-proc) (buffer-substring-no-properties start end))
    (when and-go (inf-clojure-switch-to-repl t)))

  (defun my/jank-add-prompt (output)
    (if (and (string-suffix-p "\n" output) (not (string-blank-p output)))
        (concat output "jank=> ")
      output))

  (defun my/jank-with-pipe (orig &rest args)
    (let ((process-connection-type nil))
      (apply orig args)))

  (defun my/jank-repl-setup ()
    (setq-local comint-prompt-regexp "^jank=> "
                comint-prompt-read-only t
                comint-input-sender #'my/jank-send)
    (add-hook 'comint-preoutput-filter-functions #'my/jank-add-prompt nil t))

  (advice-add 'inf-clojure :around #'my/jank-with-pipe)
  (advice-add 'inf-clojure--send-string :override #'my/jank-send)
  (advice-add 'inf-clojure-eval-region :override #'my/jank-eval-region))

(use-package geiser-racket
  :ensure (geiser-racket
           :files (:defaults ("src" "src/*" "bin/*"))))

(use-package geiser-guile
  :ensure t)

(use-package compile-angel
  :ensure t
  :demand t
  :hook
  (emacs-lisp-mode-hook . compile-angel-on-save-local-mode)
  :config
  (setq compile-angel-verbose nil)
  (push "/init.el" compile-angel-excluded-path-suffixes)
  (push "/early-init.el" compile-angel-excluded-path-suffixes)
  (compile-angel-on-load-mode 1))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(auth-source-save-behavior nil)
 '(custom-safe-themes
   '("623e9fe0532cc3a0bb31929b991a16f72fad7ad9148ba2dc81e395cd70afc744"
     "0f691b0fef27fdeffb52131f21914b6819044659c785109060dbfb72d6b38246"
     default))
 '(org-agenda-files
   '("~/org/work/orgvopros.org"
     "~/org/work/bokino.org")))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
