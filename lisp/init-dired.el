;;; init-dired.el --- Dired customisations -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package dired
  :ensure nil
  :custom
  (dired-dwim-target t)
  (dired-recursive-deletes 'top)
  :config
  (require 'dired-x)
  (when-let* ((gls (executable-find "gls")))
    (setq insert-directory-program gls)))

(use-package diredfl
  :hook (dired-mode . diredfl-mode))

(use-package diff-hl
  :hook
  (prog-mode . diff-hl-mode)
  (dired-mode . diff-hl-dired-mode))

(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))

;; M-x nerd-icons-install-fonts RET

(provide 'init-dired)
;;; init-dired.el ends here


