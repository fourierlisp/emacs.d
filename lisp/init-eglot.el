;;; init-eglot.el --- LSP support via eglot          -*- lexical-binding: t; -*-

;;; Commentary:

;;; Code:

(use-package eglot
  :ensure nil
  :defer t
  :custom
  ;; 跳转到项目外部文件（如标准库、依赖源码）时继续保持 LSP 支持
  (eglot-extend-to-xref t)
  ;; 关闭项目最后一个关联 buffer 后自动退出 LSP 进程，释放内存
  (eglot-autoshutdown t)
  ;; 异步连接 LSP，避免启动大型语言服务器时界面短暂卡住（默认阻塞最多 3 秒）
  (eglot-sync-connect nil)
  ;; Emacs 30.1+ 新增：关闭事件日志缓冲，减少大项目下的性能开销
  ;; （需要排查 LSP 问题时可临时改为 '(:size 2000000 :format full)）
  (eglot-events-buffer-config '(:size 0 :format full))
  ;; 从协议层直接忽略语义高亮，兼容 Emacs 30.x/31+/ELPA 且性能更好
  (eglot-ignored-server-capabilities '(:semanticTokensProvider))
  :config
  ;; 仅在对应版本存在代码操作提示功能时生效：
  ;; - Emacs 30.x 内置版：无此变量，安全跳过
  ;; - Emacs 31 / ELPA < 1.26：配置 eglot-code-action-*
  ;; - Emacs 32 / ELPA 1.26+：配置 refactor-*
  (cond
   ((boundp 'refactor-indicator)
    (customize-set-variable 'refactor-indicator "✓")
    (customize-set-variable 'refactor-indications '(eldoc-hint)))
   ((boundp 'eglot-code-action-indicator)
    (customize-set-variable 'eglot-code-action-indicator "✓")
    (customize-set-variable 'eglot-code-action-indications '(eldoc-hint mode-line)))))


(use-package consult-eglot
  :after eglot
  :bind (:map eglot-mode-map
         ([remap xref-find-apropos] . consult-eglot-symbols)
         ("M-g s" . consult-eglot-symbols)))

(provide 'init-eglot)
;;; init-eglot.el ends here
