;;; init-flymake.el --- Configure Flymake global behaviour -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

;; Emacs 30+ 全局受信任内容目录（放顶层，启动即生效）
;; 由于该段代码主要为flymake打开权限,暂且放在这里
(when (boundp 'trusted-content)
  (add-to-list 'trusted-content
               (file-name-as-directory
                (abbreviate-file-name (file-truename user-emacs-directory)))))

(use-package flymake
  :ensure nil
  :init
  ;; 必须在 flymake 加载前设置，否则 keymap 已经绑在 left-fringe 上了
  ;; 避免与diff-hl的left0fringe冲突
  (setq flymake-fringe-indicator-position 'right-fringe)
  :hook (prog-mode . flymake-mode)
  :bind (:map flymake-mode-map
              ("C-c ! l" . flymake-show-buffer-diagnostics)
              ("C-c ! L" . flymake-show-project-diagnostics)
              ("C-c ! n" . flymake-goto-next-error)
              ("C-c ! p" . flymake-goto-prev-error)
              ("C-c ! c" . flymake-start))
  :custom
  (flymake-show-diagnostics-at-end-of-line 'nil))

(provide 'init-flymake)
;;; init-flymake.el ends here
