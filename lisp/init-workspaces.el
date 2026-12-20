;;; init-workspaces.el --- Tab-bar and bufferlo workspace management -*- lexical-binding: t; byte-compile-warnings:(not unresolved free-vars) -*-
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
  (defun hhb/tab-bar-tab-padding (name _tab _i)
    (concat " " name " "))
  :custom-face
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
          tab-bar-auto-width nil
          tab-bar-separator " "
          tab-bar-tab-name-truncated-max 18
          ;; Emacs 30 格式化管线(核心机制)
          tab-bar-tab-name-format-functions
          '(tab-bar-tab-name-format-truncated
            tab-bar-tab-name-format-hints
            tab-bar-tab-name-format-close-button
            hhb/tab-bar-tab-padding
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
  :bind (("C-x B"   . bufferlo-find-buffer-switch)
         ("C-c w i" . bufferlo-ibuffer)
         ("C-c w -" . bufferlo-remove)
         ("C-c w l" . bufferlo-bm-tab-load)
         ("C-c w s" . bufferlo-bm-tab-save)
         ("C-c w k" . bufferlo-bm-close)
         )
  :custom
  ;; 1. 隔离与 ibuffer 增强（必须在加载/开启 bufferlo-mode 前设置）
  (bufferlo-prefer-local-buffers 'tabs)          ; C-x <left>/<right> 只在当前 Tab 内切 buffer
  (bufferlo-ibuffer-bind-local-buffer-filter t)  ; ibuffer 中绑定 / l (局部) 与 / L (孤儿)
  (bufferlo-ibuffer-bind-keys t)                 ; ibuffer 中绑定 - 移出当前工作区
  ;; 2. 稳定性与防误删策略
  (bufferlo-bookmark-tab-replace-policy 'new)
  (bufferlo-bookmark-tab-duplicate-policy 'raise)
  (bufferlo-kill-modified-buffers-policy nil)
  (bufferlo-close-tab-kill-buffers-prompt t)
  (bufferlo-bookmark-tab-save-on-close 'when-bookmarked)
  ;; 3. 原生书签式持久化（定时保存 + 退出保存 + 启动自动恢复）
  (bufferlo-bookmarks-auto-save-interval 120)
  (bufferlo-bookmarks-save-at-emacs-exit 'all)
  (bufferlo-bookmarks-load-at-emacs-startup 'pred)
  (bufferlo-bookmarks-load-predicate-functions (list #'hhb/bufferlo-bookmarks-load-p))
  (bufferlo-bookmark-inhibit-bookmark-point t)

  ;; 排除隐藏 Buffer 和 *Help*/*Messages*/*Completions* 等临时特殊 Buffer，避免书签保存报错
  (bufferlo-bookmark-buffers-exclude-filters
   (list (rx bos " " (1+ anything))          ; 忽略空格开头的内部隐藏 buffer
         (rx bos "*" (1+ anything) "*")))    ; 忽略 *...* 特殊 buffer
  :config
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

  ;; 2) 双重保险：防止其他命令（如 C-c w i ）触发子 Frame 的 tab 初始化时误清主 Frame
  (defun hhb/bufferlo-guard-tab-post-open (orig-fn tab &rest args)
    (when (memq tab (frame-parameter nil 'tabs))
      (apply orig-fn tab args)))
  (advice-add 'bufferlo--tab-include-exclude-buffers :around #'hhb/bufferlo-guard-tab-post-open)

  (bufferlo-mode 1)

  ;; 零维护适配 Consult（新版 Consult 下按 o <空格> 或 < o 可临时切看其他 Tab 的 buffer）
  (with-eval-after-load 'consult
    (setq consult-buffer-list-function #'bufferlo-local-buffers))

  ;; 给 Emacs 30 内置 which-key 的 C-c w 前缀起一个友好的分组名
  (with-eval-after-load 'which-key
    (which-key-add-key-based-replacements "C-c w" "workspace")))

(provide 'init-workspaces)
;;; init-workspaces.el ends here
