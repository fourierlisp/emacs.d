;;; init-project.el --- minimalist setting -*- lexical-binding: t -*-
;;; Commentary:
;; Project management and xref search using built-in packages.
;;; Code:

(use-package xref
  :ensure nil
  :defer t
  :config
  (when (executable-find "rg")
    (setopt xref-search-program 'ripgrep)))

(use-package project
  :ensure nil
  :demand t
  :custom
  (project-vc-extra-root-markers '(".project" "pyproject.toml" "package.json"))
  (project-mode-line t))

(provide 'init-project)
;;; init-project.el ends here
