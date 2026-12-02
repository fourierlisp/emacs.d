;;; init-windows.el --- Buile-in minimalist window and workspace setup -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

;; 分屏布局撤销/重做
(use-package winner
  :ensure nil
  :hook (after-init . winner-mode)
  )

;; 内置标签栏：
(use-package tab-bar
  :ensure nil
  :defer t
  :config
  (setopt tab-bar-show t
          tab-bar-close-button-show nil
          tab-bar-new-button-show nil
          tab-bar-new-tab-choice "*scratch*"
          tab-bar-tab-hints t
          tab-bar-select-tab-modifiers '(meta))) ; 按 M-1 ~ M-8 切对应标签，M-9 切最后一个

;; Bufferlo：基于原生帧/标签参数的 Buffer 隔离 + 书签式持久工作区
(use-package bufferlo
  :ensure t
  :demand t
  :defines consult-buffer-list-function
  ;; 使用官方短别名绑定，完美适配 Emacs 30+ 内置 which-key 菜单提示
  :bind (("C-x B"   . bufferlo-switch-to-buffer) ; 保留 C-x b 给 Consult；C-u C-x B 可看全局
         ("C-c w i" . bufferlo-ibuffer)          ; 仅管理当前 Tab 的 Buffer（/ L 可看孤儿 buffer）
         ("C-c w -" . bufferlo-remove)           ; 将当前 Buffer 移出当前 Tab（不杀 buffer）
         ("C-c w j" . bufferlo-bm-raise)         ; 社区高频神键：按名字直达已打开的书签 Tab
         ("C-c w s" . bufferlo-bm-tab-save)      ; 保存当前 Tab 为命名书签
         ("C-c w u" . bufferlo-bm-tab-save-curr) ; 立即更新当前 Tab 书签状态
         ("C-c w l" . bufferlo-bm-tab-load)      ; 加载某个已保存的 Tab 书签
         ("C-c w k" . bufferlo-bm-close)         ; 关闭当前书签 Tab 并按策略清理其独占 Buffer
         ("C-c w S" . bufferlo-set-save)         ; 保存多个 Tab 为一套书签集
         ("C-c w L" . bufferlo-bms-load)         ; 批量加载多个书签
         ("C-c w b" . bufferlo-bury)                         ; 看完一眼直接 bury 并踢出当前 Tab
         ("C-c w c" . bufferlo-remove-non-exclusive-buffers)); 一键清理当前 Tab 里所有从别的 Tab 借来的文件) 
  :custom
  ;; 1. 隔离与 ibuffer 增强（必须在开启 bufferlo-mode 前设置）
  (bufferlo-prefer-local-buffers 'tabs)          ; C-x <left>/<right> 只在当前 Tab 内切 buffer
  (bufferlo-ibuffer-bind-local-buffer-filter t)  ; ibuffer 中绑定 / l (局部) 与 / L (孤儿)
  (bufferlo-ibuffer-bind-keys t)                 ; ibuffer 中绑定 - 移出当前工作区

  ;; 2. 稳定性与防误删策略
  (bufferlo-kill-modified-buffers-policy nil)    ; 遇未保存修改时按 Emacs 原生方式询问
  (bufferlo-close-tab-kill-buffers-prompt t)     ; 关 Tab 连带清理 buffer 前二次确认
  (bufferlo-bookmark-tab-save-on-close 'when-bookmarked) ; 关闭已加书签的 Tab 时自动更新书签

  ;; 3. 原生书签式持久化（定时保存 + 退出保存 + 启动自动恢复）
  (bufferlo-bookmarks-auto-save-interval 120)     ; 每 2 分钟静默保存活跃的书签工作区
  (bufferlo-bookmarks-save-at-emacs-exit 'all)    ; 退出 Emacs 时保存活跃书签
  (bufferlo-bookmarks-load-at-emacs-startup 'all) ; 启动时自动恢复已保存的工作区
  (bufferlo-bookmark-inhibit-bookmark-point t)
  :config
  ;; 确保上述所有选项生效后再启用 mode
  (bufferlo-mode 1)

  ;; 零维护适配 Consult（新版 Consult 下按 o <空格> 或 < o 可临时切看其他 Tab 的 buffer）
  (with-eval-after-load 'consult
    (setq consult-buffer-list-function #'bufferlo-local-buffers)))

(provide 'init-windows)
;;; init-windows.el ends here
