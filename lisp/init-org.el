;;; init-org.el --- Org-mode config -*- lexical-binding: t; byte-compile-warnings:(not unresolved free-vars); -*-
;;; Commentary:
;;; Code:

(use-package org
  :ensure nil
  :preface
  (defun hhb/org-prose-setup ()
    "为Org文档配置舒适的阅读与写作排版"
    (visual-line-mode 1)
    (setq-local line-spacing 0.2)
    (setq-local cursor-type 'bar)
    (setq-local show-trailing-whitespace nil)
    (electric-pair-local-mode -1))
  :hook (org-mode . hhb/org-prose-setup)
  :custom
  (org-hide-emphasis-markers t)
  (org-pretty-entities t)
  (org-use-sub-superscripts '{})
  ;; (org-edit-src-content-indentation 0)  ;; 代码块内容顶格不额外缩进
  (org-tags-column 0)
  (org-log-into-drawer t)
   ;; 图片实时预览（笔记与博客通用）
  (org-startup-with-inline-images t)
  (org-image-actual-width '(700)))      ;; 有 #+ATTR_HTML :width 时按设定显示，否则默认 600px

(use-package olivetti
  :hook (org-mode . olivetti-mode)
  :custom
  (olivetti-body-width 91))


;;; --- Org 导出 HTML 代码块语法高亮（通用） ---
(use-package htmlize
  :defer t)


;; 通用图片粘贴与清理管理：
;; 1. 普通笔记自动按当前文件名归档至 ./images/当前笔记名/
;; 2. 博客目录（~/blog/posts 与 drafts）由 init-blog.el 自动接管至 ../images/当前文章名/
(use-package org-download
  :after org
  :preface
  (defun hhb/org-setup-download-dir ()
    "为普通 Org 笔记按文件名自动设置独立的图片子目录。"
    (when (and buffer-file-name
               (not (local-variable-p 'org-download-image-dir)))
      (setq-local org-download-image-dir
                  (concat "./images/" (file-name-base buffer-file-name)))))

  (defun hhb/org-clean-unused-images ()
    "清理当前 Org 文件专属图片目录中，已不再被引用的孤儿图片（安全移至回收站）。"
    (interactive)
    (unless (and buffer-file-name (derived-mode-p 'org-mode))
      (user-error "请在已保存的 Org 文件中执行此命令！"))
    (let* ((img-dir (expand-file-name org-download-image-dir
                                      (file-name-directory buffer-file-name)))
           (expected-base (file-name-base buffer-file-name)))
      ;; 安全防呆：确保只清理与当前文件同名的专属子目录，绝不误伤共享目录
      (unless (and (file-directory-p img-dir)
                   (string= (file-name-nondirectory (directory-file-name img-dir))
                            expected-base))
        (user-error "当前笔记没有专属图片子目录（%s），跳过清理以防误删！" img-dir))
      (let* ((case-fold-search t)
             (content (buffer-substring-no-properties (point-min) (point-max)))
             (all-images (directory-files img-dir t
                                          "\\.\\(png\\|jpe?g\\|gif\\|webp\\|svg\\)$"))
             (unused '()))
        (dolist (img all-images)
          (let ((fname (file-name-nondirectory img)))
            (unless (string-match-p (regexp-quote fname) content)
              (push img unused))))
        (if (null unused)
            (message "非常干净！当前笔记的图片目录没有多余废图。")
          (dolist (img unused)
            (when (y-or-n-p (format "将未引用的图片 %s 移至回收站? "
                                    (file-name-nondirectory img)))
              (move-file-to-trash img)))
          ;; 如果子目录已清空，顺便询问是否删除空目录
          (when (and (directory-empty-p img-dir)
                     (y-or-n-p (format "图片子目录已空，是否删除空目录 %s? " img-dir)))
            (delete-directory img-dir))
          (message "当前笔记的图片清理完成！")))))
  :hook ((org-mode . org-download-enable)
         (org-mode . hhb/org-setup-download-dir))
  :bind (:map org-mode-map
              ("C-c i y" . org-download-clipboard)      ;; 粘贴截图
              ("C-c i d" . org-download-delete)         ;; 删除当前行图片（含硬盘原文件）
              ("C-c i c" . hhb/org-clean-unused-images)) ;; 清理当前文档未引用的废图
  :config
  (setq-default org-download-method 'directory
                org-download-image-dir "./images"
                org-download-heading-lvl nil
                org-download-timestamp "%Y%m%d-%H%M%S_"
                org-download-annotate-function (lambda (_link) "")))

(provide 'init-org)
;;; init-org.el ends here
