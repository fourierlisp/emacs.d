;; init-project.el --- Built-in minimalist project management -*- lexical-binding: t -*-

;;; Commentary:
;; Project management using built-in project.el.

;;; Code:

(use-package project
  :ensure nil
  :defer t
  :custom
  (project-vc-extra-root-markers '(".project" "pyproject.toml" "Cargo.toml" "package.json"))
  (project-mode-line t)
  :config
  (when (executable-find "rg")
    (setopt xref-search-program 'ripgrep))

  ;;当consult可用时，用 consult-ripgrep 接管 C-x p g
  (when (fboundp 'consult-ripgrep)
    (keymap-set project-prefix-map "g" #'consult-ripgrep)))

(provide 'init-project)
;;; init-project.el ends here
