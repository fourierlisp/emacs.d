;; init-project.el --- Built-in minimalist project management -*- lexical-binding: t -*-

;;; Commentary:
;; Project management using built-in project.el.

;;; Code:

(use-package project
  :ensure nil
  :defer t
  :config
  (setopt project-vc-extra-root-markers '(".project")))

(provide 'init-project)
;;; init-project.el ends here
