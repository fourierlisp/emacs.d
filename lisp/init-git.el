;;; init-git.el --- Git support -*- lexical-binding: t; byte-compile-warnings:(not unresolved free-vars) -*-
;;; Commentary:
;; Keep only the essential parts from Purcell's code.

;;; Code:

;; Git 配置文件语法高亮 (.gitignore, .gitconfig 等)
(use-package git-modes
  :defer t)

(use-package git-timemachine
  :bind ("C-x v t" . git-timemachine-toggle))

(use-package git-link
  ;; 绑定快捷键（同时会自动实现延迟加载，不拖慢启动）
  :bind (("C-x v w" . git-link)         ; w = web link（当前行/选区）
         ("C-x v W" . git-link-commit)) ; 当前 commit 链接
  :custom
  ;; 强烈推荐：设为 t 后，链接会使用 commit SHA 而不是分支名（生成永久链接）
  ;; 这样以后别人改了文件导致行号变化，你发出去的历史链接依然指向正确的代码
  (git-link-use-commit t)
  ;; 可选：如果你希望生成链接的同时直接用浏览器打开它，可以把下面设为 t
  ;; (git-link-open-in-browser t)
  )

;; Magit 核心配置
(use-package magit
  :defer t
  :init
  ;; 注意：必须在 :init 中用 setq 设置，切勿放进 :custom，否则会导致启动时立即加载 Magit
  ;; 可选：启用更顺手的全局快捷键 (C-x g, C-c g, C-c f)；不写则保持默认 (C-x g, C-x M-g, C-c M-g)
  (setq magit-define-global-key-bindings 'recommended)
  :hook (git-commit-mode . goto-address-mode)
  :custom
  ;; 所有可见 hunk 都显示词级 diff（若遇超大 diff 觉得卡，可改为 t 只高亮当前 hunk）
  (magit-diff-refine-hunk 'all)
  ;; diff 中回车优先打开工作区可编辑文件，而非只读历史快照
  (magit-diff-visit-prefer-worktree t)
  ;; 以下两项必须成对使用：全屏打开 magit-status，按 q 退出时真正恢复原有分屏布局
  (magit-display-buffer-function #'magit-display-buffer-fullframe-status-v1)
  (magit-bury-buffer-function #'magit-restore-window-configuration))

(provide 'init-git)
;;; init-git.el ends here
