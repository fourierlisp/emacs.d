;;; init-sessions.el --- Built-in minimalist session setup -*- lexical-binding: t -*-
;;; Code:

;; 1. 历史记录持久化
(use-package savehist
  :ensure nil
  :hook (after-init . savehist-mode)
  :custom
  (history-length 1000)
  (history-delete-duplicates t)
  (savehist-additional-variables '(search-ring regexp-search-ring)))

;; 2. 自动记住每个文件的光标位置
(use-package saveplace
  :ensure nil
  :hook (after-init . save-place-mode))

;; 3. 最近打开的文件列表（C-x C-r 快速打开，排除远程与临时文件）
(use-package recentf
  :ensure nil
  :hook ((after-init . recentf-mode)
         (kill-emacs . recentf-cleanup))
  :bind ("C-x C-r" . recentf-open)
  :custom
  (recentf-max-saved-items 300)
  (recentf-exclude '("/tmp/" "^/ssh:" "^/sudo:" "COMMIT_EDITMSG\\'")))


;; 4. 分屏布局撤销/重做（配合 repeat-mode，按一次 C-c <left> 后可连按方向键）
(use-package winner
  :ensure nil
  :hook (after-init . winner-mode))


;; 5. 项目管理（普通目录放个空 .project 文件也能识别为项目）
(use-package project
  :ensure nil
  :custom
  (project-vc-extra-root-markers '(".project")))

;; 6. 内置标签栏：单 Tab 自动隐藏，多 Tab 自动显现
(use-package tab-bar
  :ensure nil
  :custom
  (tab-bar-show 1)
  (tab-bar-close-button-show nil)
  (tab-bar-new-button-show nil)
  (tab-bar-new-tab-choice "*scratch*"))

(provide 'init-sessions)
;;; init-sessions.el ends here
