;;; init-misc.el --- Miscellaneous config -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package eldoc
  :ensure nil
  :defer t ;; 启动时别主动替我跑(require 'eldoc)
  :custom
  ;; 允许 Eldoc 组合显示多源信息（如同时展示 Flymake 报错与 Eglot 文档）
  (eldoc-documentation-strategy #'eldoc-documentation-compose))

(provide 'init-misc)
;;; init-misc.el ends here
