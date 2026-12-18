;;; init-workspaces.el --- Tab-bar and bufferlo workspace management -*- lexical-binding: t -*-
;;; Commentary:
;; Workspace isolation and bookmark-based persistence using built-in tab-bar
;; and bufferlo (designed for Emacs 30+).
;;; Code:

;; 内置标签栏：作为工作区容器
(use-package tab-bar
  :ensure nil
  :demand t
  :preface
  ;; Emacs 30+ 专用：给每个标签左右各加 1 个空格留白，不贴边
  (defun my/tab-bar-tab-padding (name _tab _i)
    (concat " " name " "))
  :custom-face
  ;; 去掉复古 3D 边框 + 缩小字号（保留当前主题配色，显式防止非激活标签继承粗体）
  (tab-bar ((t (:box nil :height 0.85))))
  (tab-bar-tab ((t (:box nil :weight bold))))
  (tab-bar-tab-inactive ((t (:box nil :weight normal))))
  :config
  (setopt tab-bar-show t
          tab-bar-close-button-show nil
          tab-bar-new-button-show nil
          tab-bar-new-tab-choice "*scratch*"
          tab-bar-tab-hints t
          tab-bar-select-tab-modifiers '(meta)
          tab-bar-auto-width nil              ; [核心] 禁止拉伸填满整行，宽度自适应文字
          tab-bar-separator " "               ; 标签之间留 1 格空隙
          tab-bar-tab-name-truncated-max 18   ; 单个标签最长 18 字符，防止超长文件名撑爆
          ;; Emacs 30 格式化管线：截断 -> 序号 -> 关闭按钮 -> 左右留白 -> 上色
          tab-bar-tab-name-format-functions
          '(tab-bar-tab-name-format-truncated
            tab-bar-tab-name-format-hints
            tab-bar-tab-name-format-close-button
            my/tab-bar-tab-padding
            tab-bar-tab-name-format-face))

  (tab-bar-mode 1))


;; Bufferlo：基于原生帧/标签参数的 Buffer 隔离 + 书签式持久工作区
(keymap-global-unset "C-c w")

(use-package bufferlo
  :demand t
  :defines consult-buffer-list-function
  :preface
  (defun hhb/bufferlo-bookmarks-load-p (bookmark-name)
    "自动加载名称包含\"=al\"(auto-load)标记的bufferlo书签。"
    (string-match-p (rx "=al") bookmark-name))
  ;; 使用官方短别名绑定，完美适配 Emacs 30+ 内置 which-key 菜单提示
  :bind (("C-x B"   . bufferlo-switch-to-buffer) ; 保留 C-x b 给 Consult；C-u C-x B 可看全局
         ("C-c w i" . bufferlo-ibuffer)          ; / L 可看孤儿 buffer
         ("C-c w -" . bufferlo-remove)           ; 将当前 Buffer 移出当前 Tab（不杀 buffer）
         ("C-c w j" . bufferlo-bm-raise)
         ("C-c w s" . bufferlo-bm-tab-save)
         ("C-c w u" . bufferlo-bm-tab-save-curr) ; 立即更新当前 Tab 书签状态
         ("C-c w l" . bufferlo-bm-tab-load)
         ("C-c w L" . bufferlo-bms-load)
         ("C-c w k" . bufferlo-bm-close)
         ("C-c w S" . bufferlo-set-save)         ; 保存多个 Tab 为一套书签集
         ("C-c w O" . bufferlo-set-load)
         ("C-c w b" . bufferlo-bury)
         ("C-c w c" . bufferlo-remove-non-exclusive-buffers))
  :custom
  ;; 1. 隔离与 ibuffer 增强（必须在加载/开启 bufferlo-mode 前设置）
  (bufferlo-prefer-local-buffers 'tabs)          ; C-x <left>/<right> 只在当前 Tab 内切 buffer
  (bufferlo-ibuffer-bind-local-buffer-filter t)  ; ibuffer 中绑定 / l (局部) 与 / L (孤儿)
  (bufferlo-ibuffer-bind-keys t)                 ; ibuffer 中绑定 - 移出当前工作区

  ;; 2. 稳定性与防误删策略
  (bufferlo-bookmark-tab-replace-policy 'new)    ; 解决 C-c w L 互冲
  (bufferlo-bookmark-tab-duplicate-policy 'raise)
  (bufferlo-kill-modified-buffers-policy nil)
  (bufferlo-close-tab-kill-buffers-prompt t)
  (bufferlo-bookmark-tab-save-on-close 'when-bookmarked)

  ;; 3. 原生书签式持久化（定时保存 + 退出保存 + 启动自动恢复）
  (bufferlo-bookmarks-auto-save-interval 120)
  (bufferlo-bookmarks-save-at-emacs-exit 'all)
  (bufferlo-bookmarks-load-at-emacs-startup 'pred)
  (bufferlo-bookmarks-load-at-emacs-startup-tabs-make-frame nil) ; 复用初始窗口，不另开新 Frame
  (bufferlo-bookmarks-load-predicate-functions (list #'hhb/bufferlo-bookmarks-load-p))
  (bufferlo-bookmark-inhibit-bookmark-point t)

  ;; 排除隐藏 Buffer 和 *Help*/*Messages*/*Completions* 等临时特殊 Buffer，避免书签保存报错
  (bufferlo-bookmark-buffers-exclude-filters
   (list (rx bos " " (1+ anything))          ; 忽略空格开头的内部隐藏 buffer
         (rx bos "*" (1+ anything) "*")))    ; 忽略 *...* 特殊 buffer
  :config
  (bufferlo-mode 1)

  ;; 修复 bufferlo 1.2 与 Corfu/posframe 等子 Frame 冲突的上游 Bug：
  ;; 1) 遍历活跃书签时过滤掉子 Frame（如 EmacsCorfuGUI），避免误触其 tab 初始化
  (defun hhb/bufferlo-ignore-child-frames (args)
    (let* ((frames (or (nth 0 args) (frame-list)))
           (top-frames (seq-filter
                        (lambda (f)
                          (and (null (frame-parameter f 'parent-frame))
                               (null (frame-parameter f 'no-accept-focus))))
                        frames)))
      (cons top-frames (cdr args))))
  (advice-add 'bufferlo--active-bookmarks :filter-args #'hhb/bufferlo-ignore-child-frames)

  ;; 2) 双重保险：防止其他命令（如 C-c w i / C-c w c）触发子 Frame 的 tab 初始化时误清主 Frame
  (defun hhb/bufferlo-guard-tab-post-open (orig-fn tab)
    (when (memq tab (frame-parameter nil 'tabs))
      (funcall orig-fn tab)))
  (advice-add 'bufferlo--tab-include-exclude-buffers :around #'hhb/bufferlo-guard-tab-post-open)

  ;; 零维护适配 Consult（新版 Consult 下按 o <空格> 或 < o 可临时切看其他 Tab 的 buffer）
  (with-eval-after-load 'consult
    (setq consult-buffer-list-function #'bufferlo-local-buffers)))


(provide 'init-workspaces)
;;; init-workspaces.el ends here
