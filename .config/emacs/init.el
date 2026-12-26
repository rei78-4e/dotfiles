;;; init.el --- Rei78 Emacs config -*- lexical-binding: t; -*-

;;; Commentary:
;; Org とプログラミングの両方に使う構成。組み込みの Eglot / Flymake と
;; Apheleia を中心に、外部の LSP・フォーマッタを利用する。

;;; Package bootstrap

(require 'package)

;; Keep third-party byte/native compilation noise out of the startup UI.
(setq native-comp-async-report-warnings-errors 'silent
      byte-compile-warnings '(not obsolete free-vars unresolved noruntime lexical make-local)
      warning-suppress-types '((bytecomp) (comp) (native-compiler))
      warning-suppress-log-types '((bytecomp) (comp) (native-compiler)))

(add-to-list 'display-buffer-alist
             '("\\`\\*Warnings\\*\\'" . (display-buffer-no-window)))
(add-to-list 'display-buffer-alist
             '("\\`\\*Compile-Log\\*\\'" . (display-buffer-no-window)))

(defconst rei78/opaque-ui-background "#fffaf3")
(defconst rei78/opaque-ui-background-active "#f2e9e1")
(defconst rei78/buffer-alpha-background 100
  "Frame background opacity, matching Kitty's opaque Rose Pine Dawn setup.")

(defconst rei78/instance-subdir
  (if (getenv "EMACS_SCRATCHPAD") "scratchpad/" "")
  "Per-daemon state directory beneath the Emacs XDG directories.")

(when (getenv "EMACS_SCRATCHPAD")
  (setq frame-title-format "Scratchpad Emacs"))

(defconst rei78/cache-dir
  (expand-file-name (concat "emacs/" rei78/instance-subdir)
                    (or (getenv "XDG_CACHE_HOME") "~/.cache/")))

(defconst rei78/state-dir
  (expand-file-name (concat "emacs/" rei78/instance-subdir)
                    (or (getenv "XDG_STATE_HOME") "~/.local/state/")))

(defconst rei78/data-dir
  (expand-file-name "emacs/" (or (getenv "XDG_DATA_HOME") "~/.local/share/")))

(defconst rei78/config-dir
  (file-name-directory (or load-file-name buffer-file-name)))

(dolist (dir (list rei78/cache-dir rei78/state-dir rei78/data-dir))
  (unless (file-directory-p dir)
    (make-directory dir t)))

(setq package-archives
      '(("gnu" . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa" . "https://melpa.org/packages/")))

(setq package-user-dir (expand-file-name "elpa" rei78/data-dir)
      ;; `package-gnupghome-dir' is initialized from the default
      ;; `package-user-dir', so it must be moved along with it.  Otherwise
      ;; signature checks run against a nonexistent GnuPG home and every
      ;; signed archive download fails with `bad-signature'.
      package-gnupghome-dir (expand-file-name "gnupg" package-user-dir))

;; `package-vc' downloads archive metadata without importing the keyring
;; first, so do it here once the package directory is known.
(let ((keyring (expand-file-name "package-keyring.gpg" data-directory)))
  (when (and (file-exists-p keyring)
             (not (file-exists-p (expand-file-name "pubring.kbx"
                                                   package-gnupghome-dir))))
    (condition-case err
        (package-import-keyring keyring)
      (error (message "package: cannot import keyring: %s"
                      (error-message-string err))))))

;; Load `package-vc' before the archives are read so its read hook can reuse
;; the cached `elpa-packages.eld' files instead of downloading them on every
;; start.
(require 'package-vc)

(package-initialize)

(defconst rei78/package-archive-max-age (* 3 24 60 60)
  "Maximum age of a cached package archive before refreshing it.")

(defun rei78/package-archives-fresh-p ()
  "Return non-nil if all cached package archives are fresh."
  (and package-archive-contents
       (catch 'stale
         (dolist (archive package-archives)
           (let* ((name (car archive))
                  (file (expand-file-name
                         (format "archives/%s/archive-contents" name)
                         package-user-dir)))
             (when (or (not (file-exists-p file))
                       (> (float-time (time-subtract
                                       (current-time)
                                       (file-attribute-modification-time
                                        (file-attributes file))))
                          rei78/package-archive-max-age))
               (throw 'stale nil))))
         t)))

(unless (rei78/package-archives-fresh-p)
  (package-refresh-contents))

(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t
      use-package-always-defer t
      use-package-expand-minimally t)

(use-package autothemer :ensure t)

;; Rose Pine Dawn is vendored with this configuration, so keep package
;; management exclusively on package.el and load the local theme directly.
(add-to-list 'custom-theme-load-path (expand-file-name "themes/" rei78/config-dir))

;;; Evil must see these before any Evil-related package is loaded.

(setq evil-want-keybinding nil
      evil-want-C-u-scroll t
      evil-want-C-i-jump nil
      evil-undo-system 'undo-redo
      evil-respect-visual-line-mode nil
      evil-default-cursor 'box
      evil-normal-state-cursor 'box
      evil-emacs-state-cursor 'box
      evil-visual-state-cursor 'box
      evil-insert-state-cursor 'bar
      evil-replace-state-cursor 'bar
      evil-operator-state-cursor 'hbar
      evil-motion-state-cursor 'box)

(defconst rei78/terminal-cursor-shapes
  '((box . "\e[2 q")
    (bar . "\e[6 q")
    (hbar . "\e[4 q"))
  "DECSCUSR cursor shape escape sequences for terminal Emacs.")

(defun rei78/set-cursor-shape (shape)
  "Set cursor SHAPE in GUI and terminal frames."
  (setq-default cursor-type shape)
  (setq cursor-type shape)
  (unless (display-graphic-p)
    (let ((sequence (alist-get shape rei78/terminal-cursor-shapes)))
      (when sequence
        (send-string-to-terminal sequence)))))

(defun rei78/apply-evil-cursor-shape ()
  "Apply cursor shape for the current Evil state."
  (rei78/set-cursor-shape
   (pcase (and (boundp 'evil-state) evil-state)
     ('insert 'bar)
     ('replace 'bar)
     ('operator 'hbar)
     ('normal 'box)
     ('visual 'box)
     ('motion 'box)
     ('emacs 'box)
     (_ 'box))))

;;; lightweight effects
(use-package ultra-scroll
  :demand t
  :config
  (ultra-scroll-mode 1))
(setq eglot-events-buffer-config '(:size 0)) ; ログを切って高速化
(setq read-process-output-max (* 1024 1024))
(use-package gcmh
  :demand t
  :config
  (gcmh-mode 1))
(global-so-long-mode 1) ; 長い行でのフリーズを防ぐ

;;; Files, backups, and XDG-friendly state

(setq backup-directory-alist `(("." . ,(expand-file-name "backup/" rei78/cache-dir)))
      auto-save-file-name-transforms `((".*" ,(expand-file-name "auto-save/" rei78/cache-dir) t))
      auto-save-list-file-prefix (expand-file-name "auto-save-list/.saves-" rei78/cache-dir)
      create-lockfiles nil
      custom-file (expand-file-name "custom.el" rei78/state-dir)
      recentf-save-file (expand-file-name "recentf" rei78/state-dir)
      savehist-file (expand-file-name "savehist" rei78/state-dir)
      bookmark-default-file (expand-file-name "bookmarks" rei78/state-dir))

(dolist (dir (list (expand-file-name "backup/" rei78/cache-dir)
                   (expand-file-name "auto-save/" rei78/cache-dir)
                   (expand-file-name "auto-save-list/" rei78/cache-dir)))
  (unless (file-directory-p dir)
    (make-directory dir t)))

;;; Core editor behavior

(setq inhibit-startup-screen t
      ring-bell-function #'ignore
      visible-bell nil
      use-short-answers t
      confirm-kill-processes nil
      sentence-end-double-space nil
      require-final-newline t
      scroll-margin 3
      scroll-conservatively 101
      scroll-preserve-screen-position t
      scroll-step 1
      auto-window-vscroll nil
      fast-but-imprecise-scrolling t
      next-screen-context-lines 3
      tab-width 2
      standard-indent 2
      fill-column 100
      indent-tabs-mode nil)

(setq isearch-lazy-count t)
(setq lazy-count-prefix-format "%s/%s ")

;; On PGTK/Wayland every blink re-sends the text-input cursor rectangle and
;; makes the fcitx5 candidate window jump, so keep the caret static.
(blink-cursor-mode -1)

(setq-default tab-width 2
              indent-tabs-mode nil
              truncate-lines nil)

(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)

(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8)

(column-number-mode 1)
(size-indication-mode 1)
(show-paren-mode 1)
(global-auto-revert-mode 1)
(delete-selection-mode 1)
(savehist-mode 1)
(recentf-mode 1)
(winner-mode 1)

(setq auto-revert-verbose nil
      global-auto-revert-non-file-buffers t)

(setq-default show-trailing-whitespace nil)

;; `yank' normally prefers Emacs's kill ring.  Use the desktop clipboard first
;; so text copied in another Wayland application can be pasted with C-y; it
;; still falls back to the latest killed text when no clipboard is available.
(global-set-key (kbd "C-y") #'clipboard-yank)
(global-set-key (kbd "C-S-v") #'clipboard-yank)

(defun rei78/save-all-buffers ()
  "Save modified file buffers without prompting."
  (save-some-buffers t))

(add-hook 'focus-out-hook #'rei78/save-all-buffers)

(defface rei78-dangerous-char
  '((t (:background "red" :foreground "white" :weight bold)))
  "Face for invisible or bidi control characters.")

(defface rei78-visible-whitespace
  '((t (:background "#f0cfd4" :foreground "#575279")))
  "Face for trailing whitespace and blank lines at the end of a file.")

(defconst rei78/hidden-char-font-lock-keywords
  '(("[\u00AD\u034F\u061C\u180E\u200B-\u200F\u202A-\u202E\u2060-\u2069\uFEFF]"
     0 'rei78-dangerous-char prepend)
    ("[ \t]+$" 0 'rei78-visible-whitespace prepend)
    ("\n\\(\\(?:[ \t]*\n\\)\\{2,\\}\\)\\'"
     1 'rei78-visible-whitespace prepend)))

(defun rei78/apply-hidden-char-keywords ()
  "Highlight hidden characters and suspicious trailing whitespace in every buffer."
  (font-lock-remove-keywords nil rei78/hidden-char-font-lock-keywords)
  (font-lock-add-keywords nil rei78/hidden-char-font-lock-keywords 'append)
  (setq-local font-lock-multiline t)
  (when font-lock-mode
    (font-lock-flush)))

(add-hook 'after-change-major-mode-hook #'rei78/apply-hidden-char-keywords)
(add-hook 'font-lock-mode-hook #'rei78/apply-hidden-char-keywords)
;; Buffers created before this file was loaded also need the keywords.
(dolist (buffer (buffer-list))
  (with-current-buffer buffer
    (rei78/apply-hidden-char-keywords)))

;;; UI

;; Use Unicode box-drawing characters (┌─┐│└┘) for TTY window and child-frame borders.
(when (fboundp 'standard-display-unicode-special-glyphs)
  (standard-display-unicode-special-glyphs))

(defconst rei78/transparent-background-faces
  '(default
    fringe
    line-number
    line-number-current-line
    vertical-border
    internal-border
    fill-column-indicator
    display-fill-column-indicator)
  "Buffer faces that should inherit the transparent frame background.")

;; Disabled so mode-line and other UI faces use the theme defaults.
;; (defconst rei78/opaque-ui-faces
;;   '((menu . rei78/opaque-ui-background-active)
;;     (tab-bar . rei78/opaque-ui-background-active)
;;     (tab-bar-tab . rei78/opaque-ui-background)
;;     (tab-bar-tab-inactive . rei78/opaque-ui-background-active)
;;     (tab-bar-tab-group-current . rei78/opaque-ui-background)
;;     (tab-bar-tab-group-inactive . rei78/opaque-ui-background-active)
;;     (tab-bar-tab-ungrouped . rei78/opaque-ui-background-active)
;;     (tab-line . rei78/opaque-ui-background)
;;     (tab-line-tab . rei78/opaque-ui-background-active)
;;     (tab-line-tab-current . rei78/opaque-ui-background-active)
;;     (tab-line-tab-inactive . rei78/opaque-ui-background)
;;     (tab-line-highlight . rei78/opaque-ui-background-active)
;;     (tab-line-close-highlight . rei78/opaque-ui-background-active)
;;     (header-line . rei78/opaque-ui-background)
;;     (header-line-highlight . rei78/opaque-ui-background-active)
;;     (mode-line . rei78/opaque-ui-background-active)
;;     (mode-line-active . rei78/opaque-ui-background-active)
;;     (mode-line-inactive . rei78/opaque-ui-background)
;;     (mode-line-highlight . rei78/opaque-ui-background-active))
;;   "UI faces that should stay opaque in GUI frames.")

(defun rei78/style-tab-line (&optional frame)
  "Give tabs a flat appearance with a clear selected state in FRAME."
  (dolist (spec '((tab-bar :background "#f2e9e1" :foreground "#797593"
                           :box nil :height 1.0 :extend t)
                  (tab-bar-tab :background "#ffffff" :foreground "#575279"
                               :weight bold
                               :underline '(:color "#b4637a" :style line)
                               :box nil)
                  (tab-bar-tab-inactive :background "#f2e9e1" :foreground "#b0abb8"
                                        :weight normal :box nil :underline nil)
                  (tab-bar-tab-group-current :background "#f2e9e1" :foreground "#575279"
                                             :weight bold :box nil)
                  (tab-bar-tab-group-inactive :background "#f2e9e1" :foreground "#b0abb8"
                                              :weight normal :box nil)
                  (tab-bar-tab-ungrouped :background "#f2e9e1" :foreground "#b0abb8"
                                         :box nil)
                  (tab-line :background "#f2e9e1" :foreground "#797593" :box nil :extend t)
                  (tab-line-tab :background "#f2e9e1" :foreground "#b0abb8" :box nil)
                  (tab-line-tab-inactive :background "#f2e9e1" :foreground "#b0abb8" :box nil)
                  (tab-line-tab-current :background "#ffffff" :foreground "#575279"
                                        :weight bold :box nil
                                        :underline '(:color "#b4637a" :style line))))
    ;; Update the global face as well as FRAME.  This is necessary when Emacs
    ;; starts as a daemon: its initial frame is terminal-only, while the GUI
    ;; frame is created later by emacsclient.
    (apply #'set-face-attribute (car spec) t (cdr spec))
    (apply #'set-face-attribute (car spec) frame (cdr spec))))

(defun rei78/apply-frame-appearance (&optional frame)
  "Apply frame appearance settings to FRAME."
  (let ((frame (or frame (selected-frame))))
    (dolist (face rei78/transparent-background-faces)
      (when (facep face)
        (set-face-attribute face frame :background 'unspecified)
        (set-face-attribute face t :background 'unspecified)))
    (if (display-graphic-p frame)
        (progn
          (set-frame-parameter frame 'alpha '(100 . 100))
          ;; The titled scratchpad frame stays opaque to avoid a PGTK shm crash.
          (set-frame-parameter frame 'alpha-background
                               (if (equal (frame-parameter frame 'title) "Scratchpad Emacs")
                                   100
                                 rei78/buffer-alpha-background))
          ;; Disabled so mode-line and other UI faces use the theme defaults.
          ;; (dolist (entry rei78/opaque-ui-faces)
          ;;   (let ((face (car entry))
          ;;         (background (symbol-value (cdr entry))))
          ;;     (when (facep face)
          ;;       (set-face-attribute face frame :background background)
          ;;       (set-face-attribute face t :background background))))
          (rei78/style-tab-line frame))
      (modify-frame-parameters frame '((background-color . "unspecified-bg"))))))

(defun rei78/reapply-frame-appearance (&rest _)
  "Reapply frame appearance after theme changes."
  (dolist (frame (frame-list))
    (rei78/apply-frame-appearance frame)))

(add-to-list 'default-frame-alist '(alpha . (100 . 100)))
(add-to-list 'default-frame-alist `(alpha-background . ,rei78/buffer-alpha-background))
(add-hook 'after-make-frame-functions #'rei78/apply-frame-appearance)
(add-hook 'window-setup-hook #'rei78/reapply-frame-appearance)
(advice-add 'load-theme :after #'rei78/reapply-frame-appearance)
(rei78/apply-frame-appearance)

(defconst rei78/default-font-family "Victor Mono")
(defconst rei78/default-font-height 115)
(defconst rei78/cjk-font-family "Noto Sans CJK JP")
(defconst rei78/icon-font-family "Symbols Nerd Font Mono")

(use-package ligature
  :config
  (ligature-set-ligatures '(prog-mode org-mode)
                          '("->" "=>" "==" "!=" ">=" "<=" "::" "|>" "<|" "&&" "||"
                            "++" "..." "<-" "</" "/>"))
  (global-ligature-mode t))

(add-to-list 'default-frame-alist
             `(font . ,(format "%s-%d" rei78/default-font-family (/ rei78/default-font-height 10))))

(defun rei78/apply-fonts (&optional frame)
  "Apply the configured fonts to graphical FRAME.

When Emacs runs as a daemon, its init file has no graphical frame yet.  The
optional FRAME argument lets `after-make-frame-functions' apply the font as
soon as an emacsclient GUI frame is created."
  (let ((frame (or frame (selected-frame))))
    (when (display-graphic-p frame)
      (with-selected-frame frame
        (when (member rei78/default-font-family (font-family-list))
          (set-face-attribute 'default frame
                              :family rei78/default-font-family
                              :weight 'semi-bold
                              :height rei78/default-font-height))
        (when (member rei78/cjk-font-family (font-family-list))
          (dolist (charset '(kana han cjk-misc))
            (set-fontset-font t charset
                              (font-spec :family rei78/cjk-font-family)
                              frame)))
        ;; Nerd Font icons live mostly in Unicode private-use areas.  Append
        ;; the symbols-only font as a fallback so it fills missing glyphs
        ;; without replacing ordinary text, Japanese, or emoji glyphs.
        (when (member rei78/icon-font-family (font-family-list))
          (set-fontset-font t 'unicode
                            (font-spec :family rei78/icon-font-family)
                            frame 'append))))))

(add-hook 'after-make-frame-functions #'rei78/apply-fonts)
(rei78/apply-fonts)

(defun rei78/tab-line-buffer-name (buffer &optional _buffers)
  "Return a compact tab label for BUFFER."
  (format " %s " (truncate-string-to-width (buffer-name buffer) 24 nil nil "…")))

(setq tab-bar-show t
      tab-bar-close-button-show nil
      tab-bar-new-button-show nil
      tab-bar-separator ""
      tab-line-close-button-show nil
      tab-line-new-button-show nil
      tab-line-separator " "
      tab-line-tab-name-function #'rei78/tab-line-buffer-name)

(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode)
  (tool-bar-mode -1))
(tab-bar-mode 1)
(global-tab-line-mode -1)

;; Load Org's faces before enabling the theme.  Otherwise faces created only
;; when Org loads (notably TODO/DONE) retain Emacs's bright default colors.
(require 'org)
(load-theme 'modus-operandi t)

(defun rei78/toggle-theme ()
  "Reload the configured theme."
  (interactive)
  (mapc #'disable-theme custom-enabled-themes)
  (load-theme 'modus-operandi t))

(use-package doom-modeline
  :hook (after-init . doom-modeline-mode)
  :custom
  (doom-modeline-height 22)
  (doom-modeline-buffer-file-name-style 'auto)
  (doom-modeline-icon t))

(use-package which-key
  :ensure nil
  :hook (after-init . which-key-mode)
  :custom
  (which-key-idle-delay 0.4))

;;; Evil and leader keys

(use-package evil-numbers
  :after evil
  :demand t)

(use-package evil
  :demand t
  :config
  (evil-mode 1)
  (when (getenv "EMACS_SCRATCHPAD")
    (evil-insert-state))
  (define-key evil-insert-state-map (kbd "C-y") #'clipboard-yank)
  (define-key evil-normal-state-map (kbd "C-S-v") #'clipboard-yank)
  (define-key evil-emacs-state-map (kbd "C-y") #'clipboard-yank)
  (dolist (hook '(evil-normal-state-entry-hook
                  evil-insert-state-entry-hook
                  evil-visual-state-entry-hook
                  evil-replace-state-entry-hook
                  evil-operator-state-entry-hook
                  evil-motion-state-entry-hook
                  evil-emacs-state-entry-hook))
    (add-hook hook #'rei78/apply-evil-cursor-shape))
  (rei78/apply-evil-cursor-shape)
  (define-key evil-normal-state-map (kbd "U") #'evil-redo)
  (define-key evil-normal-state-map (kbd "C-b") nil)
  (define-key evil-normal-state-map (kbd "C-a") #'evil-numbers/inc-at-pt)
  (define-key evil-normal-state-map (kbd "C-x") #'evil-numbers/dec-at-pt))

(use-package evil-escape
  :after evil
  :demand t
  :custom
  (evil-escape-key-sequence "jj")
  (evil-escape-delay 0.2)
  (evil-escape-excluded-states '(normal visual replace operator motion emacs))
  :config
  (evil-escape-mode 1))

(use-package evil-collection
  :after evil
  :demand t
  :config
  (evil-collection-init))

(use-package eat
  :commands eat
  :hook (eat-mode . evil-insert-state))

(use-package agent-shell
  :commands (agent-shell
             agent-shell-new-shell
             agent-shell-toggle)
  :config
  (with-eval-after-load 'evil
    (evil-set-initial-state 'agent-shell-diff-mode 'emacs)))

(use-package general
  :demand t
  :after evil
  :config
  (general-create-definer rei78/leader
    :states '(normal visual motion)
    :keymaps 'override
    :prefix "SPC"
    :non-normal-prefix "C-SPC")

  (defun rei78/toggle-term--current-buffer ()
    "Return the live toggle terminal buffer for the selected frame, or nil."
    (let ((buffer (frame-parameter nil 'rei78/eat-buffer)))
      (when (buffer-live-p buffer)
        buffer)))

  (defun rei78/toggle-term--buffer ()
    "Return the reusable toggle terminal buffer for the current frame."
    (let ((buffer (rei78/toggle-term--current-buffer)))
      (when (and buffer
                 (not (process-live-p (get-buffer-process buffer))))
        (kill-buffer buffer)
        (set-frame-parameter nil 'rei78/eat-buffer nil)
        (setq buffer nil))
      (or buffer
          ;; Pass a non-numeric argument so `eat' creates a dedicated buffer
          ;; for this frame instead of sharing the global `*eat*' buffer.
          ;; Preserve the current layout because the toggle function places
          ;; the buffer in its own bottom side window below.
          (let ((new-buffer (save-window-excursion (eat nil t))))
            (set-frame-parameter nil 'rei78/eat-buffer new-buffer)
            new-buffer))))

  (defun rei78/toggle-term--cleanup-frame (frame)
    "Kill FRAME's toggle terminal buffer when FRAME is deleted."
    (let ((buffer (frame-parameter frame 'rei78/eat-buffer)))
      (when (buffer-live-p buffer)
        (when-let* ((process (get-buffer-process buffer)))
          (set-process-query-on-exit-flag process nil))
        (kill-buffer buffer))))

  (add-hook 'delete-frame-functions #'rei78/toggle-term--cleanup-frame)

  (defun rei78/toggle-term ()
    "Toggle a reusable terminal for the current frame in a bottom side window."
    (interactive)
    (let* ((buffer (rei78/toggle-term--current-buffer))
           (window (and buffer
                        (get-buffer-window buffer (selected-frame)))))
      (if (window-live-p window)
          (delete-window window)
        (let ((window
               (display-buffer-in-side-window
                (rei78/toggle-term--buffer)
                '((side . bottom)
                  (slot . -1)
                  (window-height . 0.33)
                  (window-parameters . ((no-delete-other-windows . t)))))))
          (set-window-dedicated-p window t)
          (select-window window)
          (when (fboundp 'evil-insert-state)
            (evil-insert-state))))))

  (global-set-key (kbd "C-\\") #'rei78/toggle-term)

  (rei78/leader
    "SPC" '(execute-extended-command :which-key "M-x")
    "d" '(dired-jump :which-key "filer")
    "n" '(consult-focus-lines :which-key "hide non-matches")
    "f" '(rei78/fzf-find-file :which-key "find files")
    "/" '(consult-ripgrep :which-key "grep")
    "m" '(consult-mark :which-key "marks")
    "u" '(undo-redo :which-key "undo redo")
    "s" '(consult-imenu :which-key "outline")
    "S" '(consult-org-heading :which-key "org headings")
    "c" '(:ignore t :which-key "clojure")
    "cj" '(cider-jack-in :which-key "jack-in")
    "ce" '(cider-eval-last-sexp :which-key "eval sexp")
    "cb" '(cider-eval-buffer :which-key "eval buffer")
    "cn" '(cider-repl-set-ns :which-key "set ns")
    "t" '(:ignore t :which-key "toggle")
    "tb" '(rei78/toggle-theme :which-key "toggle theme")
    "tt" '(rei78/toggle-term :which-key "terminal")
    "o" '(:ignore t :which-key "org")
    "ot" '(org-todo :which-key "todo state")
    "oc" '(org-toggle-checkbox :which-key "toggle checkbox")
    "ol" '(org-insert-link :which-key "insert link")
    "oo" '(org-open-at-point :which-key "open link")
    "oi" '(org-toggle-inline-images :which-key "toggle images")
    "ok" '(org-kanban/initialize-at-end :which-key "kanban board")
    "oK" '(org-kanban/shift :which-key "shift kanban row")))

;; (global-set-key (kbd "C-s") #'save-buffer)

;;; Completion, search, and navigation

(use-package vertico
  :hook (after-init . vertico-mode))

(defconst rei78/vertico-posframe-mirror-buffer " *vertico-posframe-mirror*")

(defun rei78/posframe-set-fixed-size-in-characters (set-size size-info)
  "Set fixed posframe SIZE-INFO in character units."
  (let ((posframe (plist-get size-info :posframe))
        (width (plist-get size-info :width))
        (height (plist-get size-info :height)))
    (if (and width height)
        (progn
          (set-frame-size posframe width height)
          (setq-local posframe--last-posframe-size size-info))
      (funcall set-size size-info))))

(defun rei78/posframe-center-with-parent-metrics (info)
  "Center a fixed Vertico posframe using its parent frame metrics."
  (let* ((parent (plist-get info :parent-frame))
         (parent-width (plist-get info :parent-frame-width))
         (parent-height (plist-get info :parent-frame-height))
         (width (min vertico-posframe-width (frame-width parent)))
         (height (min vertico-posframe-height (frame-height parent)))
         (border-pixels (* 2 vertico-posframe-border-width))
         (pixel-width (+ border-pixels (* width (frame-char-width parent))))
         (pixel-height (+ border-pixels (* height (frame-char-height parent)))))
    (cons (max 0 (/ (- parent-width pixel-width) 2))
          (max 0 (/ (- parent-height pixel-height) 2)))))

(defun rei78/posframe-mirror-live-minibuffer (show buffer-or-name &rest args)
  "Display a snapshot of a live minibuffer instead of the buffer itself."
  (if (not (and (buffer-live-p (get-buffer buffer-or-name))
                (minibufferp (get-buffer buffer-or-name))))
      (apply show buffer-or-name args)
    (let* ((parts
            (with-current-buffer buffer-or-name
              (let ((count (and (boundp 'vertico--count-ov)
                                (overlayp vertico--count-ov)
                                (overlay-get vertico--count-ov 'before-string)))
                    (candidates (and (boundp 'vertico--candidates-ov)
                                     (overlayp vertico--candidates-ov)
                                     (overlay-get vertico--candidates-ov 'before-string))))
                (list (or count "")
                      (buffer-substring (point-min) (point-max))
                      (or candidates "")))))
           (count-width (length (car parts)))
           (string (apply #'concat parts))
           (window-point (plist-get args :window-point)))
      (with-current-buffer (get-buffer-create rei78/vertico-posframe-mirror-buffer)
        (setq-local face-remapping-alist nil
                    text-scale-mode nil
                    text-scale-mode-amount 0))
      (setq args (plist-put args :string string))
      (when window-point
        (setq args (plist-put args :window-point (+ count-width window-point))))
      ;; The standard handler tests whether the displayed buffer itself is a
      ;; minibuffer.  The mirror is intentionally not one, so Vertico's exit
      ;; hook below is responsible for hiding it.
      (setq args (plist-put args :hidehandler nil))
      (prog1 (apply show rei78/vertico-posframe-mirror-buffer args)
        ;; `posframe--create-posframe' calls `text-scale-set'.  On a daemon
        ;; child frame its bogus initial line height can leave a 1/21 face
        ;; remap behind, so reset the display-only mirror after creation too.
        (with-current-buffer rei78/vertico-posframe-mirror-buffer
          (setq-local face-remapping-alist nil
                      text-scale-mode nil
                      text-scale-mode-amount 0))
        (force-window-update rei78/vertico-posframe-mirror-buffer)))))

(defun rei78/posframe-hide-minibuffer-mirror (hide buffer-or-name)
  "Hide BUFFER-OR-NAME and its Vertico mirror, when applicable."
  (prog1 (funcall hide buffer-or-name)
    (when (and (buffer-live-p (get-buffer buffer-or-name))
               (minibufferp (get-buffer buffer-or-name)))
      (funcall hide rei78/vertico-posframe-mirror-buffer))))

;; Show minibuffer completion UIs such as M-x in a centered floating frame.
(use-package vertico-posframe
  :after vertico
  :demand t
  :custom
  (vertico-posframe-poshandler #'rei78/posframe-center-with-parent-metrics)
  (vertico-posframe-width 100)
  (vertico-posframe-height 20)
  :config
  (advice-add 'posframe-show :around #'rei78/posframe-mirror-live-minibuffer)
  (advice-add 'posframe-hide :around #'rei78/posframe-hide-minibuffer-mirror)
  (advice-add 'posframe--set-frame-size
              :around #'rei78/posframe-set-fixed-size-in-characters)
  (vertico-posframe-mode 1))

(use-package hotfuzz
  :demand t)

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles hotfuzz partial-completion basic)))))

(use-package marginalia
  :hook (after-init . marginalia-mode))

(use-package consult
  :bind (("C-x b" . consult-buffer)
         ("M-y" . consult-yank-pop))
  :custom
  (consult-fd-args "fd --color=never --hidden --no-require-git --exclude .git")
  (consult-ripgrep-args "rg --null --line-buffered --color=never --max-columns=1000 --path-separator / --smart-case --hidden --glob !.git"))

(use-package beframe
  :demand t
  :bind ("C-c b" . beframe-prefix-map)
  :config
  (beframe-mode 1)
  (with-eval-after-load 'consult
    (defun rei78/consult-beframe-buffer-list (&optional frame)
      "Return FRAME's Beframe buffers sorted by visibility."
      (beframe-buffer-list frame :sort #'beframe-buffer-sort-visibility))
    (setq consult-buffer-list-function #'rei78/consult-beframe-buffer-list)))

(defconst rei78/fzf-fd-args
  '("fd" "--color=never" "--hidden" "--no-require-git"
    "--exclude" ".git"
    "--exclude" ".cache"
    "--exclude" "node_modules")
  "Base `fd' arguments used by `rei78/fzf-find-file'.")

(defun rei78/fzf-find-file (&optional dir initial)
  "Find files with `fd' and `fzf --filter' in DIR via Consult."
  (interactive "P")
  (require 'consult)
  (if (not (and (executable-find "fd") (executable-find "fzf")))
      (consult-fd dir initial)
    (pcase-let* ((`(,prompt ,paths ,dir) (consult--directory-prompt "Fzf" dir))
                 (default-directory dir)
                 (search-args (unless (equal paths '("."))
                                (mapcan (lambda (p) (list "--search-path" p)) paths)))
                 (fd-args (append rei78/fzf-fd-args search-args))
                 (fd-cmd (mapconcat #'shell-quote-argument fd-args " "))
                 (builder
                  (lambda (input)
                    (if (string-blank-p input)
                        (append fd-args '("--max-results" "200"))
                      (list "sh" "-c"
                            (concat fd-cmd " | fzf --filter=\"$1\" | head -n 200")
                            "fzf-find" input))))
                 (async
                  (consult--process-collection builder
                    :min-input 0
                    :throttle 0.05
                    :debounce 0.05
                    :file-handler t
                    :transform (consult--async-map
                                (lambda (x) (string-remove-prefix "./" x))))))
      (find-file-other-tab
       (consult--read async
                      :prompt prompt
                      :sort nil
                      :require-match t
                      :initial initial
                      :add-history (thing-at-point 'filename)
                      :category 'file
                      :history '(:input consult--find-history)
                      :async-wrap (lambda (inner)
                                    (consult--async-pipeline
                                     (consult--async-split 'none)
                                     inner
                                     (consult--async-indicator)
                                     (consult--async-refresh 0.05))))))))

(defun rei78/ghq-open-repository ()
  "Select a ghq repository with fzf and open it as a project."
  (interactive)
  (require 'consult)
  (unless (and (executable-find "ghq") (executable-find "fzf"))
    (user-error "ghq and fzf are required"))
  (let* ((builder
          (lambda (input)
            (if (string-blank-p input)
                (list "ghq" "list" "--full-path")
              (list "sh" "-c"
                    "ghq list --full-path | fzf --filter=\"$1\""
                    "ghq-fzf" input))))
         (async
          (consult--process-collection
              builder
            :min-input 0
            :throttle 0.1
            :debounce 0.1
            :transform (consult--async-map #'abbreviate-file-name)))
         (candidate
          (consult--read async
                         :prompt "Repository: "
                         :sort nil
                         :require-match t
                         :category 'file
                         :state (consult--state-with-return
                                 (consult--file-preview) #'ignore)))
         (dir (and candidate (expand-file-name candidate))))
    (when dir
      (let ((default-directory (file-name-directory dir)))
        (when-let* ((pr (project-current nil dir)))
          (project-remember-project pr)))
      (find-file dir))))

(global-set-key (kbd "C-c g") #'rei78/ghq-open-repository)

(with-eval-after-load 'general
  (rei78/leader
    "p" '(:ignore t :which-key "project")
    "pg" '(rei78/ghq-open-repository :which-key "open ghq repository")))

(use-package corfu
  :hook (after-init . global-corfu-mode)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.15)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  (corfu-quit-no-match 'separator)
  :bind (:map corfu-map
              ("RET" . corfu-insert)
              ("<return>" . corfu-insert)))

(use-package cape
  :after corfu
  :demand t
  :init
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (setq completion-at-point-functions
        (cons #'cape-file
              (delq #'cape-file completion-at-point-functions)))
  :config
  (defun rei78/enable-path-completion ()
    "Prefer file-path completion in the current buffer.

`cape-file' completes relative paths after `./' and absolute paths after `/'.
It is installed buffer-locally so LSP completion remains available for normal
identifiers."
    (setq-local completion-at-point-functions
                (cons #'cape-file
                      (delq #'cape-file completion-at-point-functions))))
  (add-hook 'prog-mode-hook #'rei78/enable-path-completion)
  (add-hook 'eglot-managed-mode-hook #'rei78/enable-path-completion))

;;; Programming

;; Import direnv environments buffer-locally.  In projects whose .envrc uses
;; `use flake`, formatters and language servers from `nix develop` become
;; available to Apheleia and Eglot without changing the daemon-wide PATH.
(use-package envrc
  :demand t
  :config
  (envrc-global-mode 1))

;; These packages provide major modes and font-lock for languages also used in
;; the Neovim configuration.  Built-in modes cover C/C++, Python, shell,
;; JavaScript, CSS, and JSON; the packages below cover the remaining formats.
(use-package nix-mode :mode "\\.nix\\'")
(use-package rust-mode :mode "\\.rs\\'")
(use-package go-mode :mode "\\.go\\'")
(use-package lua-mode :mode "\\.lua\\'")
(use-package zig-mode :mode "\\.zig\\'")
(use-package typst-ts-mode :mode "\\.typ\\'")
(use-package websocket)
;; Drop any unregistered checkout left behind by an interrupted clone so
;; noninteractive daemon startup does not block on an overwrite prompt.
(let ((dir (expand-file-name "typst-preview" package-user-dir)))
  (when (and (file-directory-p dir)
             (not (package-installed-p 'typst-preview)))
    (delete-directory dir t)))
(use-package typst-preview
  :vc (:url "https://github.com/havarddj/typst-preview.el" :rev :newest)
  :commands (typst-preview-mode
             typst-preview-start
             typst-preview-stop
             typst-preview-restart
             typst-preview-send-position
             typst-preview-open-browser)
  :custom
  (typst-preview-browser "xwidget"))
(use-package kdl-mode :mode "\\.kdl\\'")
(use-package json-mode :mode "\\.jsonc?\\'")
(use-package web-mode
  :mode ("\\.astro\\'" "\\.tsx?\\'" "\\.jsx\\'"))

;; Clojure editing and REPL support come from package.el (MELPA / ELPA).
;; clojure-mode supplies the .clj/.cljc/.cljs/.edn autoloads, clojure-ts-mode
;; provides the tree-sitter major modes, lispyville handles structural editing
;; under evil, and CIDER supplies cider-jack-in / cider-connect against a
;; running nREPL.  Emacs 31 installs the Clojure tree-sitter grammar on first
;; use, so no manual `treesit-install-language-grammar' step is needed here.
(use-package clojure-mode)
(use-package clojure-ts-mode)
(dolist (m '((clojure-mode . clojure-ts-mode)
             (clojurescript-mode . clojure-ts-clojurescript-mode)
             (clojurec-mode . clojure-ts-clojurec-mode)))
  (add-to-list 'major-mode-remap-alist m))
(use-package lispyville
  :hook (clojure-ts-mode . lispyville-mode)
  :config (lispyville-set-key-theme '(operators c-w additional slurp/barf-cp)))
(use-package cider
  ;; clojure-lsp (via Eglot) owns xref/definition jumps; CIDER keeps the
  ;; REPL-connected dynamic information (eval, eldoc, completion).  Use :init
  ;; because `cider-mode' is autoloaded from cider-mode.el, not cider.el.
  :init (setq cider-use-xref nil))

(defun rei78/scratchpad-frame-p ()
  "Return non-nil when the selected frame is the Scratchpad Emacs frame."
  (equal (frame-parameter nil 'title) "Scratchpad Emacs"))

;; Format supported buffers asynchronously on save, preserving point and
;; scroll position.  Apheleia already maps shfmt, nixfmt, rustfmt, gofmt,
;; stylua, clang-format, taplo, and Prettier-backed web modes.
(use-package apheleia
  :demand t
  :config
  ;; Match the Neovim setup by using the installed Biome binary for web data
  ;; formats instead of requiring a project-local Prettier installation.
  (setf (alist-get 'biome apheleia-formatters)
        '("biome" "format" "--stdin-file-path" filepath))
  (dolist (mode '(js-mode js-ts-mode json-mode json-ts-mode css-mode css-ts-mode
                          typescript-ts-mode tsx-ts-mode))
    (setf (alist-get mode apheleia-mode-alist) 'biome))
  (dolist (mode '(python-mode python-ts-mode))
    (setf (alist-get mode apheleia-mode-alist) 'ruff))
  ;; The scratchpad is a titled frame in the regular daemon, not a separate
  ;; process, so inhibit each operation according to the selected frame.
  (add-to-list 'apheleia-skip-functions #'rei78/scratchpad-frame-p)
  (apheleia-global-mode 1))

;; Eglot expands LSP completion snippets through yasnippet.  Without it,
;; snippet placeholders such as `${1:}` are inserted as literal text.
;; Enable yas-minor-mode only in Eglot-managed buffers so the global completion
;; stack is left untouched.
(use-package yasnippet
  :demand t
  :hook (eglot-managed-mode . yas-minor-mode))

;; flake.nix and Clojure project files act as project roots even without VCS.
;; Without this Eglot (and project.el) cannot find a project in such trees.
(with-eval-after-load 'project
  (dolist (marker '("flake.nix" "deps.edn" "project.clj" "bb.edn"))
    (add-to-list 'project-vc-extra-root-markers marker)))

(defun rei78/clojure-eglot-ensure ()
  "Start Eglot in Clojure buffers only when clojure-lsp is on PATH."
  (when (executable-find "clojure-lsp")
    (eglot-ensure)))

;; Eglot is built into Emacs.  It starts the same language servers used by the
;; rest of this dotfiles setup and publishes diagnostics through Flymake.
(use-package eglot
  :ensure nil
  :demand t
  :hook ((nix-mode . eglot-ensure)
         (rust-mode . eglot-ensure)
         (go-mode . eglot-ensure)
         (zig-mode . eglot-ensure)
         (typst-ts-mode . eglot-ensure)
         (python-mode . eglot-ensure)
         (python-ts-mode . eglot-ensure)
         (c-mode . eglot-ensure)
         (c++-mode . eglot-ensure)
         (js-mode . eglot-ensure)
         (json-mode . eglot-ensure)
         (css-mode . eglot-ensure)
         (html-mode . eglot-ensure)
         (html-ts-mode . eglot-ensure)
         (clojure-ts-mode . rei78/clojure-eglot-ensure))
  :config
  (dolist (entry
           '(((clojure-ts-mode clojure-mode clojurec-mode clojurescript-mode) . ("clojure-lsp"))
             ((nix-mode nix-ts-mode) . ("nil"))
             ((rust-mode rust-ts-mode) . ("rust-analyzer"))
             ((go-mode go-ts-mode) . ("gopls"))
             ((zig-mode zig-ts-mode) . ("zls"))
             ((typst-ts-mode) . ("tinymist"))
             ((python-mode python-ts-mode) . ("basedpyright-langserver" "--stdio"))
             ((c-mode c++-mode c-ts-mode c++-ts-mode) . ("clangd"))
             ((js-mode js-ts-mode json-mode json-ts-mode css-mode css-ts-mode
                       typescript-ts-mode tsx-ts-mode) . ("biome" "lsp-proxy"))
             ((html-mode html-ts-mode) . ("superhtml" "lsp"))))
    (add-to-list 'eglot-server-programs entry)))

(with-eval-after-load 'general
  (rei78/leader
    "a" '(rei78/eglot-code-actions-maybe :which-key "code action")
    "l" '(:ignore t :which-key "language")
    "ld" '(xref-find-definitions :which-key "definition")
    "lr" '(eglot-rename :which-key "rename")
    "lf" '(apheleia-format-buffer :which-key "format")
    "lh" '(eldoc-doc-buffer :which-key "doc at point")))

;; M-RET runs code actions in Eglot-managed buffers.  `org-mode-map' binds
;; M-RET to `org-meta-return' and outranks the global map, so Org keeps it.
(defun rei78/eglot-code-actions-maybe ()
  "Run `eglot-code-actions' only when the buffer has an Eglot server."
  (interactive)
  (if (eglot-current-server)
      (call-interactively #'eglot-code-actions)
    (user-error "No Eglot server in this buffer")))

(global-set-key (kbd "M-RET") #'rei78/eglot-code-actions-maybe)

;; Jinx is enabled from the after-init hooks run just below.  `jinx-mode'
;; snapshots `jinx-exclude-regexps' into a buffer-local regexp when it is
;; enabled, so the Japanese exclusion must be installed while jinx.el loads.
(with-eval-after-load 'jinx
  (add-to-list 'jinx-exclude-regexps
               '(t "[ -~]*[^\\x00-\\x7F]")))

;; The systemd daemon explicitly loads this file with --load, which happens
;; after Emacs's normal init phase.  Run deferred startup hooks once here so
;; Corfu and other `after-init-hook' packages are enabled in that case too.
(defvar rei78/after-init-hooks-ran nil)
(add-hook 'after-init-hook (lambda () (setq rei78/after-init-hooks-ran t)))
(when (and after-init-time (not rei78/after-init-hooks-ran))
  (run-hooks 'after-init-hook))

;;; Spell checking

;; Jinx needs a native module linked against Enchant, so it comes from Nix
;; (programs.emacs.extraPackages) rather than being compiled from ELPA here.
(use-package jinx
  :hook (after-init . global-jinx-mode)
  :bind (("M-$" . jinx-correct)
         ("C-M-$" . jinx-languages))
  :custom
  (jinx-languages "en_US"))

;;; Diagnostics at point

;; Eldoc is the keyboard-only channel shared by Flymake, Eglot and Jinx.
(setq eldoc-idle-delay 0.2)

(with-eval-after-load 'flymake
  ;; Summarise the most severe diagnostic at the end of the line, like
  ;; lsp-ui-sideline does, without pulling in another package.
  (setq flymake-show-diagnostics-at-end-of-line 'short))

(defun rei78/jinx-eldoc (callback &rest _)
  "Report the misspelling at point through Eldoc."
  (when-let* ((overlay (car (jinx--get-overlays (point) (1+ (point)) t))))
    (funcall callback
             (format "Jinx: %s (M-$ to correct)"
                     (buffer-substring-no-properties
                      (overlay-start overlay)
                      (overlay-end overlay))))))

(with-eval-after-load 'jinx
  (add-hook 'eldoc-documentation-functions #'rei78/jinx-eldoc))

;;; Org mode

(defun rei78/org-mode-defaults ()
  "Prose-friendly defaults for `org-mode' buffers."
  ;; Org syntax defines a TAB as eight columns.  A different value can corrupt
  ;; org-element's position cache even when indentation itself uses spaces.
  (setq-local tab-width 8
              truncate-lines nil)
  ;; Line numbers slow down scrolling in Org buffers.
  (display-line-numbers-mode -1))
;; バッファの総行数から幅を決める(スクロールで幅が変わらない)
(setq display-line-numbers-width-start t)
;; 幅は広がるだけで縮まない
(setq display-line-numbers-grow-only t)

(defun rei78/org-insert-current-timestamp ()
  "Insert the current date and time as an active Org timestamp at point."
  (interactive)
  (org-insert-time-stamp (current-time) t))

(defun rei78/org-meta-return-and-insert (&optional arg)
  "Create an Org heading with `org-meta-return', then enter Insert state."
  (interactive "P")
  (org-meta-return arg)
  (evil-insert-state))

(defun rei78/org-open-link-in-new-tab ()
  "Open the Org link at point in a new Emacs tab, if there is one."
  (interactive)
  (when (eq (org-element-type (org-element-context)) 'link)
    (tab-new)
    (org-open-at-point)))

;; http(s) リンクはシステム既定のブラウザで開く。
(use-package browse-url
  :ensure nil
  :custom
  (browse-url-browser-function #'browse-url-xdg-open))

(use-package org
  :ensure nil
  :mode ("\\.org\\'" . org-mode)
  :hook ((org-mode . visual-line-mode)
         (org-mode . rei78/org-mode-defaults))
  :custom
  (org-directory "~/org")
  (org-startup-indented t)
  (org-startup-folded 'content)
  (org-startup-with-inline-images t)
  (org-image-actual-width '(600))
  (org-pretty-entities t)
  (org-use-sub-superscripts nil)
  (org-hide-emphasis-markers t)
  (org-ellipsis " ▾")
  (org-fontify-quote-and-verse-blocks t)
  (org-return-follows-link t)
  (org-insert-heading-respect-content t)
  (org-catch-invisible-edits 'show-and-error)
  (org-auto-align-tags nil)
  (org-tags-column 0))

;; `<q' TAB などのブロックテンプレート。
(use-package org-tempo
  :ensure nil
  :after org
  :demand t)

;; Kanban board rendered as an Org dynamic block.  `org-kanban/initialize-at-end'
;; appends one to the current file; refresh it with `C-c C-c' on its
;; `#+BEGIN: kanban' line.  On a board row, `org-kanban/shift' then accepts
;; h/l to change TODO state and k/j to reorder the subtree.
(use-package org-kanban
  :after org
  :commands (org-kanban/initialize-at-end
             org-kanban/initialize-at-beginning
             org-kanban/shift
             org-kanban/next
             org-kanban/prev))

(use-package markdown-mode
  :ensure t
  :bind (:map markdown-mode-map
              ("C-c C-j" . consult-outline)))

(use-package evil-org
  :after (evil org)
  :hook (org-mode . evil-org-mode)
  :config
  (evil-org-set-key-theme '(navigation insert textobjects additional calendar))
  (evil-define-key 'normal evil-org-mode-map
    (kbd "M-<return>") #'rei78/org-meta-return-and-insert)
  (evil-define-key '(normal insert) evil-org-mode-map
    (kbd "C-c .") #'rei78/org-insert-current-timestamp
    (kbd "S-<return>") #'rei78/org-open-link-in-new-tab))

(with-eval-after-load 'org
  (define-key org-mode-map (kbd "S-<return>") #'rei78/org-open-link-in-new-tab))

(use-package org-modern
  :hook (org-mode . org-modern-mode)
  :custom
  (org-modern-star 'replace)
  (org-modern-hide-stars nil)
  (org-modern-table t)
  ;; Keep TODO keywords and tags in Org's standard text style.
  (org-modern-todo nil)
  (org-modern-tag nil)
  (org-modern-list '((?+ . "◦") (?- . "–") (?* . "•"))))

;; Keep Org markup visually quiet, but reveal the source of the element at
;; point so links such as [[URL][label]] remain straightforward to edit.
(use-package org-appear
  :after org
  :hook (org-mode . org-appear-mode)
  :custom
  (org-appear-autolinks t)
  (org-appear-autoemphasis t)
  (org-appear-autoentities t)
  (org-appear-autosubmarkers t))

;; Render Typst math and @@typst:...@@ snippets inline, revealing the source
;; with the same rules as org-appear.
;;
;; An interrupted clone leaves an unregistered checkout behind, and
;; `package-vc' then asks interactively whether to overwrite it.  That aborts
;; noninteractive startup (the systemd daemon), so drop the leftover first.
(let ((dir (expand-file-name "org-typst-inline" package-user-dir)))
  (when (and (file-directory-p dir)
             (not (package-installed-p 'org-typst-inline)))
    (delete-directory dir t)))
(use-package org-typst-inline
  :vc (:url "https://github.com/rei78-4e/org-typst-inline" :rev :newest)
  :hook (org-mode . org-typst-inline-mode)
  :custom
  (org-typst-inline-scale 2)
  (org-typst-inline-display-align 'left))

;;; Git

(use-package magit
  :bind ("C-x g" . magit-status))

(defun rei78/diff-hl-enable-gui-margin (&optional frame)
  "Show Git change markers beside line numbers in graphical FRAMEs."
  (when (display-graphic-p frame)
    (diff-hl-margin-mode 1)))

(use-package diff-hl
  :demand t
  :config
  ;; Update markers while editing as well as after saving.  `diff-hl-margin-mode'
  ;; puts them in the left margin, next to the line-number column.
  (global-diff-hl-mode 1)
  (diff-hl-flydiff-mode 1)
  (rei78/diff-hl-enable-gui-margin)
  (add-hook 'after-make-frame-functions #'rei78/diff-hl-enable-gui-margin)
  (with-eval-after-load 'magit
    (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh)))

;;; Git status in the mode line

(defconst rei78/git-status-categories
  '((conflict . "!")
    (staged . "+")
    (modified . "~")
    (deleted . "-")
    (renamed . "\u00bb")
    (untracked . "?"))
  "Ordered Git file states and the symbols shown in the mode line.")

(defconst rei78/git-status-faces
  '((conflict . doom-modeline-urgent)
    (staged . doom-modeline-info)
    (modified . doom-modeline-warning)
    (deleted . doom-modeline-urgent)
    (renamed . doom-modeline-info)
    (untracked . doom-modeline-info))
  "Faces used for each Git file state in the mode line.")

(defvar-local rei78/git-status-counts nil
  "Per-category count of changed files in the current buffer's repository.")

(defvar-local rei78/git-status--process nil
  "The Git process currently computing `rei78/git-status-counts'.")

(defun rei78/git-status--inc (counts category)
  "Increment the file count for CATEGORY in COUNTS."
  (let ((cell (assq category counts)))
    (setcdr cell (1+ (cdr cell)))))

(defun rei78/git-status--counts (output)
  "Count changed files by state from `git status --porcelain' OUTPUT."
  (let ((counts (mapcar (lambda (cell) (cons (car cell) 0))
                        rei78/git-status-categories)))
    (dolist (line (split-string output "\n" t))
      (when (>= (length line) 2)
        (let ((x (aref line 0))
              (y (aref line 1)))
          (cond
           ((and (eq x ??) (eq y ??))
            (rei78/git-status--inc counts 'untracked))
           ((or (eq x ?U) (eq y ?U)
                (and (eq x ?A) (eq y ?A))
                (and (eq x ?D) (eq y ?D)))
            (rei78/git-status--inc counts 'conflict))
           (t
            (pcase x
              ((or ?A ?M ?C ?D) (rei78/git-status--inc counts 'staged))
              (?R (rei78/git-status--inc counts 'renamed)))
            (pcase y
              (?M (rei78/git-status--inc counts 'modified))
              (?D (rei78/git-status--inc counts 'deleted))))))))
    counts))

(defun rei78/git-status-refresh ()
  "Recompute the cached Git file counts for the current buffer."
  (when (process-live-p rei78/git-status--process)
    (delete-process rei78/git-status--process))
  (setq rei78/git-status--process nil
        rei78/git-status-counts nil)
  (when-let* ((file buffer-file-name)
              ((not (file-remote-p file)))
              ((locate-dominating-file file ".git")))
    (let ((buffer (current-buffer))
          (output ""))
      (setq rei78/git-status--process
            (make-process
             :name "rei78-git-status"
             :noquery t
             :command '("git" "--no-optional-locks" "status" "--porcelain")
             :filter (lambda (_process chunk)
                       (setq output (concat output chunk)))
             :sentinel (lambda (process _event)
                         (when (and (eq (process-status process) 'exit)
                                    (zerop (process-exit-status process))
                                    (buffer-live-p buffer))
                           (with-current-buffer buffer
                             (setq rei78/git-status-counts
                                   (rei78/git-status--counts output))
                             (force-mode-line-update)))))))))

(defun rei78/git-status--kill ()
  "Stop a running Git status process when its buffer is killed."
  (when (process-live-p rei78/git-status--process)
    (delete-process rei78/git-status--process)))

(add-hook 'find-file-hook #'rei78/git-status-refresh)
(add-hook 'after-save-hook #'rei78/git-status-refresh)
(add-hook 'kill-buffer-hook #'rei78/git-status--kill)
(advice-add #'vc-refresh-state :after #'rei78/git-status-refresh)

(defconst rei78/evil-state-faces
  '((normal . doom-modeline-evil-normal-state)
    (emacs . doom-modeline-evil-emacs-state)
    (insert . doom-modeline-evil-insert-state)
    (motion . doom-modeline-evil-motion-state)
    (visual . doom-modeline-evil-visual-state)
    (operator . doom-modeline-evil-operator-state)
    (replace . doom-modeline-evil-replace-state))
  "Faces used for each Evil state in the mode line.")

(defconst rei78/evil-state-names
  '((normal . "NORMAL")
    (emacs . "EMACS")
    (insert . "INSERT")
    (motion . "MOTION")
    (visual . "VISUAL")
    (operator . "OPERATOR")
    (replace . "REPLACE"))
  "Readable names for each Evil state, shown as text in the mode line.")

(with-eval-after-load 'doom-modeline
  (doom-modeline-def-segment git-status
    "Displays Git file-change counts, e.g. `~8 -70'."
    (when rei78/git-status-counts
      (let ((parts
             (delq nil
                   (mapcar
                    (lambda (cell)
                      (let* ((category (car cell))
                             (count (cdr (assq category rei78/git-status-counts))))
                        (when (and count (> count 0))
                          (propertize (format "%s%d" (cdr cell) count)
                                      'face (cdr (assq category rei78/git-status-faces))))))
                    rei78/git-status-categories))))
        (when parts
          (concat (doom-modeline-spc) (mapconcat #'identity parts " "))))))

  (doom-modeline-def-segment evil-state
    "Displays the current Evil state as text, e.g. NORMAL."
    (when (bound-and-true-p evil-local-mode)
      (let ((name (or (cdr (assq evil-state rei78/evil-state-names))
                      (upcase (symbol-name evil-state))))
            (face (or (cdr (assq evil-state rei78/evil-state-faces))
                      'doom-modeline-evil-user-state)))
        (concat (doom-modeline-spc)
                (propertize name 'face face)
                (doom-modeline-spc)))))

  ;; Mode-line layout:
  ;; left  : evil state, Git branch, changed-file counts, path
  ;; right : lang, file size, buffer position
  (doom-modeline-def-modeline 'main
    '(evil-state
      vcs
      git-status
      buffer-info)
    '(major-mode
      buffer-size
      buffer-position)))

;;; Files

(defun rei78/dired-find-file-in-new-tab ()
  "Visit a file at point in a new tab, or a directory in the current tab."
  (interactive)
  (let ((file (dired-get-file-for-visit)))
    (if (file-directory-p file)
        (dired-find-file)
      (tab-new)
      (find-file file))))

(use-package dired
  :ensure nil
  :hook (dired-mode . dired-hide-details-mode)
  :custom
  (dired-listing-switches "-alh --group-directories-first")
  :config
  (with-eval-after-load 'evil
    (evil-define-key 'normal dired-mode-map
      (kbd "RET") #'rei78/dired-find-file-in-new-tab
      (kbd "<return>") #'rei78/dired-find-file-in-new-tab
      (kbd "l") #'rei78/dired-find-file-in-new-tab
      (kbd "h") #'dired-up-directory
      (kbd "^") #'dired-up-directory
      (kbd "q") #'quit-window)))

(defun rei78/eww-scroll-down ()
  (interactive)
  (scroll-up-command 4))

(defun rei78/eww-scroll-up ()
  (interactive)
  (scroll-down-command 4))

(use-package eww
  :ensure nil
  :bind (:map eww-mode-map
              ("SPC" . rei78/eww-scroll-down)
              ("DEL" . rei78/eww-scroll-up))
  :config
  (with-eval-after-load 'evil
    (dolist (mode '(eww-mode
                    eww-history-mode
                    eww-bookmark-mode
                    eww-buffers-mode))
      (evil-set-initial-state mode 'emacs))))

;;; Final local customizations

(when (file-exists-p custom-file)
  (load custom-file nil t))

;;; capture

(require 'org)
(require 'org-id)
(require 'vc-git)

(setq org-default-notes-file "~/org/inbox.org")
(setq org-agenda-files
      (when (file-directory-p org-directory)
        (directory-files-recursively org-directory "\\.org$")))
(setq org-todo-keywords
      '((sequence "TODO(t)" "WAIT(w)" "|" "NOTING(n)" "DONE(d)" "CANCELLED(c)")))

(defvar rei78/org-inbox-file (expand-file-name "inbox.org" org-directory)
  "The temporary Org inbox file.")

(defvar rei78/org-notes-file (expand-file-name "notes.org" org-directory)
  "The permanent Org notes file.")

(defun rei78/org-inbox-subtree-to-notes ()
  "Move the Inbox subtree at point into notes.org as a level-one entry.

  The source subtree is replaced with an ID link.  The destination root heading
  is always level one; its former TODO state, priority, and tags are omitted.
  Child headings keep their relative depth."
  (interactive)
  (unless (derived-mode-p 'org-mode)
    (user-error "This command is only available in Org buffers"))
  (unless (and buffer-file-name
               (file-equal-p buffer-file-name rei78/org-inbox-file))
    (user-error "This command only moves headings from %s" rei78/org-inbox-file))
  (org-back-to-heading t)
  (let* ((source-buffer (current-buffer))
         (title (org-get-heading t t t t))
         (id (org-id-get-create))
         (level (org-outline-level))
         (begin (point))
         (end (save-excursion (org-end-of-subtree t t)))
         (subtree (buffer-substring-no-properties begin end))
         (first-newline (or (string-match "\n" subtree) (length subtree)))
         (body (substring subtree first-newline))
         (notes-subtree
          (concat
           "* " title
           (replace-regexp-in-string
            "^\\(\\*+\\) "
            (lambda (heading)
              (let ((stars (car (split-string heading " "))))
                (concat (make-string (max 1 (1+ (- (length stars) level))) ?*) " ")))
            body)))
         (link (format "[[id:%s][%s]]" id title)))
    (with-current-buffer (find-file-noselect rei78/org-notes-file)
      (goto-char (point-max))
      (unless (bolp) (insert "\n"))
      (unless (bobp) (insert "\n"))
      (insert notes-subtree)
      (unless (bolp) (insert "\n"))
      (save-buffer))
    (org-id-add-location id rei78/org-notes-file)
    (with-current-buffer source-buffer
      (save-excursion
        (goto-char begin)
        (delete-region begin end)
        (insert (make-string level ?*) " " link "\n"))
      (save-buffer))
    (message "Moved \"%s\" to notes.org" title)))

(define-key org-mode-map (kbd "C-c C-x n") #'rei78/org-inbox-subtree-to-notes)

(defvar rei78/org-capture-git-queue nil
  "Capture files waiting to be committed as (REPOSITORY . FILE) pairs.")

(defvar rei78/org-capture-git-process nil
  "The Git process currently handling an Org capture commit.")

(defun rei78/org-capture-git-start (repository file step command)
  "Run Git COMMAND asynchronously for FILE in REPOSITORY at STEP."
  (let ((default-directory repository)
        (process-environment (cons "GIT_TERMINAL_PROMPT=0" process-environment)))
    (setq rei78/org-capture-git-process
          (make-process
           :name "org-capture-git"
           :buffer (get-buffer-create " *org-capture-git*")
           :command command
           :noquery t
           :sentinel #'rei78/org-capture-git-sentinel))
    (process-put rei78/org-capture-git-process 'repository repository)
    (process-put rei78/org-capture-git-process 'file file)
    (process-put rei78/org-capture-git-process 'step step)))

(defun rei78/org-capture-git-run-next ()
  "Start the next queued capture commit, if any."
  (unless (process-live-p rei78/org-capture-git-process)
    (when-let* ((entry (pop rei78/org-capture-git-queue))
                (repository (car entry))
                (file (cdr entry)))
      (rei78/org-capture-git-start
       repository file 'add (list "git" "add" "--" file)))))

(defun rei78/org-capture-git-sentinel (process _event)
  "Continue PROCESS's asynchronous add, check, and commit sequence."
  (when (memq (process-status process) '(exit signal))
    (let ((repository (process-get process 'repository))
          (file (process-get process 'file))
          (step (process-get process 'step))
          (status (process-exit-status process)))
      (setq rei78/org-capture-git-process nil)
      (cond
       ((not (zerop status))
        ;; `git diff --quiet' uses status 1 to report staged changes.
        (if (and (eq step 'diff) (= status 1))
            (rei78/org-capture-git-start
             repository file 'commit
             (list "git" "commit" "-m"
                   (format "org capture: %s" (format-time-string "%F %R"))
                   "--" file))
          (message "Org capture Git %s failed for %s (exit %d)"
                   step file status)
          (rei78/org-capture-git-run-next)))
       ((eq step 'add)
        (rei78/org-capture-git-start
         repository file 'diff (list "git" "diff" "--cached" "--quiet" "--" file)))
       ((eq step 'diff)
        (message "Org capture: no Git changes to commit for %s" file)
        (rei78/org-capture-git-run-next))
       ((eq step 'commit)
        (message "Org capture committed %s" file)
        (rei78/org-capture-git-run-next))))))

(defun rei78/org-capture-queue-git-commit ()
  "Asynchronously commit the file written by a finalized Org capture."
  (unless org-note-abort
    (when-let* ((file (buffer-file-name (org-capture-get :buffer)))
                (repository (vc-git-root file)))
      (let ((entry (cons repository (file-relative-name file repository))))
        (unless (member entry rei78/org-capture-git-queue)
          (push entry rei78/org-capture-git-queue))
        (rei78/org-capture-git-run-next)))))

(add-hook 'org-capture-after-finalize-hook #'rei78/org-capture-queue-git-commit)

(setq org-capture-templates
      '(        ("t" "Todo" entry
                 (file "~/org/inbox.org")
                 "* TODO %?\n:PROPERTIES:\n:CREATED: %U\n:END:\n")

                ("n" "Note" entry
                 (file "~/org/notes.org")
                 "* %?\n%U\n")

                ("j" "Journal" plain
                 (file+datetree "~/org/journal.org")
                 "%?\n")))

(global-set-key (kbd "C-c c") #'org-capture)
(global-set-key (kbd "C-c a") #'org-agenda)
