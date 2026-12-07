;;; init-org.el --- Org-mode config -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package org
  :ensure nil
  :preface
  (defun hhb/org-proe-setup ()
    "为Org文档配置舒适的阅读与写作排版"
    (visual-line-mode 1)
    (setq-local line-spacing 0.2)
    (setq-local cursor-type 'bar)
    (setq-local show-trailing-whitespace nil)
    (electric-pair-local-mode -1))
  :hook (org-mode . hhb/org-proe-setup)
  :custom
  (org-hide-emphasis-markers t)
  (org-pretty-entities t)
  (org-tags-column 0)
  (org-log-into-drawer t))


(use-package olivetti
  :hook (org-mode . olivetti-mode)
  :custom
  (olivetti-body-width 85))

(provide 'init-org)
;;; init-org.el ends here
