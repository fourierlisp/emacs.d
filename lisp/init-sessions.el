;;; init-sessions.el --- Built-in minimalist session persistence -*- lexical-binding: t -*-
;;; Commentary:
;; Session persistence using built-in packages: savehist,saveplace, and recentf.
;;; Code:

;; 历史记录持久化(命令历史、搜索历史等)
(use-package savehist
  :ensure nil
  :hook (after-init . savehist-mode)
  :custom
  (history-length 1000)
  (history-delete-duplicates t)
  (savehist-additional-variables '(search-ring regexp-search-ring)))

;; 自动记住每个文件的光标位置
(use-package saveplace
  :ensure nil
  :hook (after-init . save-place-mode))


;; Inherited from Purcell
(use-package recentf
  :ensure nil
  :hook (after-init . recentf-mode)
  :custom
  (recentf-max-saved-items 1000)
  (recentf-exclude
   '(file-remote-p
     "/tmp/"
     "/elpa.*-autoloads\\.el\\'"
     ;; Exclude the directory in .emacs.d that stores temporary files
     "/\\.emacs\\.d/var/"
     ;; 排除整个 elpa/ 或 elpa-30.1/ 目录下的所有文件
     "/elpa[^/]*/"
     ;; 排除 Emacs 内置源码目录（/usr/share/emacs/ 等）
     "/share/emacs/"
     )))

(provide 'init-sessions)
;;; init-sessions.el ends here
