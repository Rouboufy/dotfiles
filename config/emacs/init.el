;;; init.el --- Minimal Tsoding-style Emacs -*- lexical-binding: t; -*-
;; Reference: https://github.com/rexim/dotfiles/blob/master/.emacs
;; Packages are stored locally so startup never needs the network.
(add-to-list 'load-path (expand-file-name "vendor" user-emacs-directory))
(dolist (directory (directory-files (expand-file-name "vendor" user-emacs-directory) t "^[^.]"))
  (when (file-directory-p directory)
    (add-to-list 'load-path directory)))
(load (expand-file-name "vendor/loaddefs.el" user-emacs-directory) nil t)

(setq inhibit-startup-screen t
      initial-scratch-message nil
      custom-file (expand-file-name "custom.el" user-emacs-directory))
(setq-default indent-tabs-mode nil tab-width 4)
(add-to-list 'default-frame-alist '(font . "IosevkaTerm NFM-18"))
(column-number-mode 1)
(show-paren-mode 1)
(global-display-line-numbers-mode 1)
(add-to-list 'custom-theme-load-path
             (expand-file-name "vendor/gruber-darker-theme" user-emacs-directory))
(load-theme 'gruber-darker t)

;; Keep recovery files away from projects.
(let ((directory (expand-file-name "backups/" user-emacs-directory)))
  (make-directory directory t)
  (setq backup-directory-alist `(("." . ,directory))
        auto-save-file-name-transforms `((".*" ,directory t))))
(savehist-mode 1)
(save-place-mode 1)

;; Vim-style modal editing; use Emacs' built-in undo/redo.
(setq evil-undo-system 'undo-redo)
(require 'evil)
(evil-mode 1)

;; File/buffer selection and M-x, as in Tsoding's config.
(require 'ido-completing-read+)
(ido-mode 1)
(ido-everywhere 1)
(ido-ubiquitous-mode 1)
(require 'smex)
(global-set-key (kbd "M-x") #'smex)
(global-set-key (kbd "C-c C-c M-x") #'execute-extended-command)

(require 'multiple-cursors)
(global-set-key (kbd "C-S-c C-S-c") #'mc/edit-lines)
(global-set-key (kbd "C->") #'mc/mark-next-like-this)
(global-set-key (kbd "C-<") #'mc/mark-previous-like-this)
(global-set-key (kbd "C-c C-<") #'mc/mark-all-like-this)
(global-set-key (kbd "C-\"") #'mc/skip-to-next-like-this)
(global-set-key (kbd "C-:") #'mc/skip-to-previous-like-this)

(require 'move-text)
(global-set-key (kbd "M-p") #'move-text-up)
(global-set-key (kbd "M-n") #'move-text-down)

(autoload 'magit-status "magit" nil t)
(autoload 'magit-log "magit-log" nil t)
(setq magit-auto-revert-mode nil)
(global-set-key (kbd "C-c m s") #'magit-status)
(global-set-key (kbd "C-c m l") #'magit-log)

(require 'company)
(global-company-mode 1)
(require 'yasnippet)
(setq yas-snippet-dirs (list (expand-file-name "snippets" user-emacs-directory)))
(yas-global-mode 1)

(autoload 'paredit-mode "paredit" nil t)
(dolist (hook '(emacs-lisp-mode-hook lisp-mode-hook scheme-mode-hook))
  (add-hook hook #'paredit-mode))
(require 'simpc-mode)
(add-to-list 'auto-mode-alist '("\\.\\(c\\|h\\|cc\\|hh\\|cpp\\|hpp\\|cxx\\|hxx\\)\\'" . simpc-mode))

;; Built-in project tools and compilation; no background language servers.
(require 'compile)
(setq compilation-scroll-output 'first-error)
(global-set-key (kbd "C-c c") #'compile)
(global-set-key (kbd "C-c r") #'recompile)
(setq-default dired-dwim-target t)
(setq dired-listing-switches "-alh")
(load custom-file t)
;;; init.el ends here
