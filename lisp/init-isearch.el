;;; init-isearch.el -- Modern isearch settings -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package isearch
  :ensure nil
  :custom
  ;; 开启原生匹配计数(替代anzu的搜索計数功能)
  (isearch-lazy-count t)
  ;; 允许在 isearch 期间滚动屏幕而不退出搜索（Emacs 28+ 现代特性）
  (isearch-allow-scroll 'unlimited)	

  :bind
  (:map isearch-mode-map
	([remap isearch-delete-char] . isearch-del-char))

;;; 记住三个原生命令: [M-s .] [M-s M-.] [M-s _]
  )

(provide 'init-isearch)
;;; init-isearch.el ends here

