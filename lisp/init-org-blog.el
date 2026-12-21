;;; init-org-blog.el --- 个人静态博客配置 -*- lexical-binding: t; byte-compile-warnings:(not unresolved free-vars); -*-

;;; Commentary:
;; 基于 org-static-blog 的博客专属配置，包含：
;; 1. org-static-blog 核心发布参数与网页模板
;; 2. 导出 HTML 时的图片相对路径自动修正
;; 3. 博客目录专属的 org-download 按文章自动分目录规则
;; 4. 未引用孤儿图片的一键安全清理工具

;;; Code:

;; 统一管理博客本地根目录
(defconst hhb/blog-dir
  (file-name-as-directory (expand-file-name "~/blog/"))
  "博客本地根目录.")

;;; ====================================================================
;;; 1. org-static-blog 核心配置（按需延迟加载，不拖慢启动）
;;; ====================================================================
(use-package org-static-blog
  :commands (org-static-blog-publish
             org-static-blog-create-new-post
             org-static-blog-create-new-draft)
  :config
  ;; === 基础信息 ===
  (setq org-static-blog-publish-title "FourierLisp 的博客"
        org-static-blog-publish-url "https://fourierlisp.github.io/"
        org-static-blog-publish-directory hhb/blog-dir
        org-static-blog-posts-directory (expand-file-name "posts/" hhb/blog-dir)
        org-static-blog-drafts-directory (expand-file-name "drafts/" hhb/blog-dir))

  ;; === 功能开关 ===
  (setq org-static-blog-langcode "zh"           ;; 中文界面
        org-static-blog-enable-tags t           ;; 开启标签页
        org-static-blog-use-preview t           ;; 首页仅显示文章摘要
        org-static-blog-preview-link-p t        ;; 点击摘要末尾 (...) 可跳转全文
        org-static-blog-index-length 10)        ;; 首页展示最近 10 篇文章

  ;; === Org 导出设置（去掉目录和章节编号，贴近原作者极简风格）===  <=== 加在这里！
  (setq org-export-default-language "zh-CN"     ;; 中文导出（单篇需要目录时显示“目录”）
        org-export-with-toc nil                 ;; 关闭自动生成的目录
        org-export-with-section-numbers nil)    ;; 去掉标题前自动加的 "1." "2." 编号

  ;; === HTML 头部（只引入定制的 style.css）===
  (setq org-static-blog-page-header
        "<meta name=\"author\" content=\"fourierlisp\">
         <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">
         <link href=\"static/style.css\" rel=\"stylesheet\" type=\"text/css\" />")

  ;; === 极简一行式页眉导航栏（左标题，右导航）===
  (setq org-static-blog-page-preamble
        (format "<header>
                   <a class=\"site-title\" href=\"index.html\">%s</a>
                   <nav>
                     <a href=\"index.html\">首页</a>
                     <a href=\"archive.html\">归档</a>
                     <a href=\"tags.html\">标签</a>
                     <a href=\"rss.xml\">RSS</a>
                   </nav>
                 </header>"
                org-static-blog-publish-title))
  ;; <=== 修改处结束 ===>

  ;; === 页脚 ===
  (setq org-static-blog-page-postamble
        "<footer>
           <p>Built with Emacs &amp; <a href=\"https://github.com/bastibe/org-static-blog\">org-static-blog</a>.</p>
         </footer>")

  ;; === 首页顶部文字（留空保持极简）===
  (setq org-static-blog-index-front-matter "")

  ;; === 导出 HTML 时自动修正图片路径 ===
  ;; posts/*.org 内写 [[file:../images/...]] 以便在 Emacs 内实时预览；
  ;; 导出到 ~/blog/ 根目录 HTML 时，自动转为 images/...，确保本地与 GitHub Pages 均正常显示。
  (defun hhb/org-static-blog-fix-image-path (text backend _info)
    (when (org-export-derived-backend-p backend 'html)
      (replace-regexp-in-string "\\.\\./images/" "images/" text)))
  (add-to-list 'org-export-filter-final-output-functions
               #'hhb/org-static-blog-fix-image-path))

;;; ====================================================================
;;; 2. 博客专属图片归档规则（仅对 ~/blog/posts 和 drafts 生效）
;;; ====================================================================
(defun hhb/blog-setup-org-download ()
  "在博客文章或草稿中写作时，自动将 org-download 存图目录设为 ../images/文章名/."
  (when-let* ((file (buffer-file-name)))
    (let ((full-path (expand-file-name file))
          (posts-dir (expand-file-name "posts/" hhb/blog-dir))
          (drafts-dir (expand-file-name "drafts/" hhb/blog-dir)))
      (when (or (string-prefix-p posts-dir full-path)
                (string-prefix-p drafts-dir full-path))
        (setq-local org-download-image-dir
                    (concat "../images/" (file-name-base full-path)))))))

(add-hook 'org-mode-hook #'hhb/blog-setup-org-download)

;;; ====================================================================
;;; 3. 博客孤儿图片安全清理工具（M-x hhb/blog-clean-unused-images）
;;; ====================================================================
(defun hhb/blog-clean-unused-images ()
  "扫描 ~/blog/images/，找出未被任何博文或草稿引用的图片，确认后移至回收站."
  (interactive)
  (let* ((case-fold-search t)
         (img-dir (expand-file-name "images/" hhb/blog-dir))
         (posts-dir (expand-file-name "posts/" hhb/blog-dir))
         (drafts-dir (expand-file-name "drafts/" hhb/blog-dir))
         (org-files (append (when (file-directory-p posts-dir)
                              (directory-files-recursively posts-dir "\\.org$"))
                            (when (file-directory-p drafts-dir)
                              (directory-files-recursively drafts-dir "\\.org$"))))
         (all-content (mapconcat (lambda (f)
                                   (with-temp-buffer
                                     (insert-file-contents f)
                                     (buffer-string)))
                                 org-files "\n"))
         (all-images (when (file-directory-p img-dir)
                       (directory-files-recursively img-dir "\\.\\(png\\|jpe?g\\|gif\\|webp\\|svg\\)$")))
         (unused '()))
    (dolist (img all-images)
      (let ((rel-name (file-relative-name img img-dir)))
        (unless (string-match-p (regexp-quote rel-name) all-content)
          (push img unused))))
    (if (null unused)
        (message "目录非常干净，没有未使用的孤儿图片！")
      (dolist (img unused)
        (when (y-or-n-p (format "将未使用的图片 %s 移至回收站? " (file-relative-name img hhb/blog-dir)))
          (move-file-to-trash img)
          (message "已移至回收站: %s" (file-relative-name img hhb/blog-dir)))))))

(provide 'init-org-blog)
;;; init-org-blog.el ends here
