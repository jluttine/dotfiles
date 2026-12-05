;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!

(setq lsp-python-ms-executable (executable-find "python-language-server"))
(after! dap-mode
	(setq dap-python-debugger 'debugpy))


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setq user-full-name "Jaakko Luttinen"
      user-mail-address "jaakko.luttinen@iki.fi")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-unicode-font' -- for unicode glyphs
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 18))
(setq nerd-icons-font-names '("SymbolsNerdFontMono-Regular.ttf"))

;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
;(setq doom-theme 'doom-solarized-light)
(setq doom-theme 'noctalia)
;(setq doom-theme 'doom-solarized-dark-high-contrast)
;(setq doom-theme 'doom-one)

;; Quit Emacs without asking for confirmation
(setq confirm-kill-emacs nil)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;; Sort branches by the most recent commit dates
(after! magit
  (setq magit-list-refs-sortby "-committerdate"))

(use-package! eca
  :when (executable-find "eca"))

;; From here:
;; https://tecosaur.github.io/emacs-config/config.html#string-inflection
(use-package! string-inflection
  :commands (string-inflection-all-cycle
             string-inflection-toggle
             string-inflection-camelcase
             string-inflection-lower-camelcase
             string-inflection-kebab-case
             string-inflection-underscore
             string-inflection-capital-underscore
             string-inflection-upcase)
  :init
  (map! :leader :prefix ("c~" . "naming convention")
        :desc "cycle" "~" #'string-inflection-all-cycle
        :desc "toggle" "t" #'string-inflection-toggle
        :desc "CamelCase" "c" #'string-inflection-camelcase
        :desc "downCase" "d" #'string-inflection-lower-camelcase
        :desc "kebab-case" "k" #'string-inflection-kebab-case
        :desc "under_score" "_" #'string-inflection-underscore
        :desc "Upper_Score" "u" #'string-inflection-capital-underscore
        :desc "UP_CASE" "U" #'string-inflection-upcase)
  (after! evil
    (evil-define-operator evil-operator-string-inflection (beg end _type)
      "Define a new evil operator that cycles symbol casing."
      :move-point nil
      (interactive "<R>")
      (string-inflection-all-cycle)
      (setq evil-repeat-info '([?g ?~])))
    (define-key evil-normal-state-map (kbd "g~") 'evil-operator-string-inflection)))

;;(defun my/flycheck-fix-on-save ()
;;  (message "Running flycheck fix hook in %s (flycheck-mode: %s)"
;;           (buffer-name) (bound-and-true-p flycheck-mode))
;;  (when (bound-and-true-p flycheck-mode)
;;     (flycheck-fix-all-errors)))

;;(add-hook 'before-save-hook #'my/flycheck-fix-on-save -10)


(after! flycheck
  (defvar-local my/flycheck-fix-pending nil)

  (defun my/flycheck-trigger-fix-on-save ()
    (when (bound-and-true-p flycheck-mode)
      (setq my/flycheck-fix-pending t)
      (flycheck-buffer)))

  (defun my/flycheck-apply-fixes-after-check ()
    (when my/flycheck-fix-pending
      (setq my/flycheck-fix-pending nil)
      (ignore-errors
        (flycheck-fix-all-errors))
      ;; Re-save silently if applying fixes modified the buffer
      (when (buffer-modified-p)
        (let ((before-save-hook (remq #'my/flycheck-trigger-fix-on-save before-save-hook)))
          (save-buffer)))))

  (add-hook 'before-save-hook #'my/flycheck-trigger-fix-on-save)
  (add-hook 'flycheck-after-syntax-check-hook #'my/flycheck-apply-fixes-after-check))

(global-goto-address-mode +1)
