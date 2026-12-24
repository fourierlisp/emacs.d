;;; init-org-blog.el --- 个人静态博客配置 -*- lexical-binding: t; byte-compile-warnings:(not unresolved free-vars); -*-

;;; Commentary:
;; 基于 org-static-blog 的极简静态博客配置：
;; 1. 零全局污染的博客专属导出（CSS 代码高亮、HTML5 语义标签、站点根路径图片修正）
;; 2. 草稿彻底隔离：drafts/*.org -> drafts-preview/*.html + images/drafts/*（配合 .gitignore 防泄露与覆盖）
;; 3. 一键安全转正：hhb/blog-promote-draft（冲突拦截 + 自动迁移图片与更新链接）
;; 4. 仅监听 127.0.0.1 的本地预览（hhb/blog-preview，草稿中直接预览草稿页，C-u 全站强刷）
;; 5. 保守策略的孤儿图片清理（hhb/blog-clean-unused-images，C-u 纯 Dry Run）
;;
;; 推荐目录结构：
;; ~/blog/
;; ├── .gitignore       忽略 drafts/、drafts-preview/、images/drafts/
;; ├── posts/           正式文章
;; ├── drafts/          私密草稿（不入库）
;; ├── drafts-preview/  草稿本地预览 HTML（自动生成，不入库）
;; ├── images/          正式文章插图（其中 images/drafts/ 放草稿插图，不入库）
;; ├── static/          站点资源（style.css、favicon、头像等）
;; └── templates/       （可选）header.html / preamble.html / postamble.html

;;; Code:

;; Org Export 动态变量声明（保证 lexical-binding 字节编译后 let 仍为动态绑定）
(defvar org-export-default-language)
(defvar org-export-with-toc)
(defvar org-export-with-section-numbers)
(defvar org-export-filter-link-functions)
(defvar org-html-htmlize-output-type)
(defvar org-html-html5-fancy)
(defvar org-html-self-link-headlines)
(defvar org-html-prefer-user-labels)

;; Org Download & org-static-blog 动态变量声明
(defvar org-download-method)
(defvar org-download-image-dir)
(defvar org-download-heading-lvl)
(defvar org-static-blog-drafts-directory)

(declare-function org-static-blog-publish "org-static-blog")
(declare-function org-static-blog-matching-publish-filename "org-static-blog")
(declare-function org-static-blog-get-post-public-path "org-static-blog")

(defconst hhb/blog-dir
  (file-name-as-directory (expand-file-name "~/blog/"))
  "博客本地根目录.")

;;; ====================================================================
;;; 1. org-static-blog 核心配置（按需延迟加载，不拖慢启动）
;;; ====================================================================
(use-package org-static-blog
  :commands (org-static-blog-publish
             org-static-blog-publish-file
             org-static-blog-create-new-post
             org-static-blog-create-new-draft)
  :config
  ;; === 基础路径与站点信息 ===
  (setq org-static-blog-publish-title "FourierLisp 的博客"
        org-static-blog-publish-url "https://fourierlisp.github.io/"
        org-static-blog-publish-directory hhb/blog-dir
        org-static-blog-posts-directory (expand-file-name "posts/" hhb/blog-dir)
        org-static-blog-drafts-directory (expand-file-name "drafts/" hhb/blog-dir))

  ;; === 站点功能置 ===
  (setq org-static-blog-langcode "zh"
        org-static-blog-enable-tags t
        org-static-blog-use-preview t
        org-static-blog-preview-link-p t
        org-static-blog-preview-ellipsis "<span class=\"read-more\">继续阅读 →</span>"
        org-static-blog-index-length 10
        org-static-blog-index-front-matter "")

                                        ; 彻底关闭 RSS 生成
  (advice-add 'org-static-blog-assemble-rss :override #'ignore)

  ;; === 草稿 HTML 发布隔离：强制输出到 drafts-preview/ 子目录 ===
  ;; 彻底避免：1) 草稿 HTML 落入根目录被误推 GitHub；2) 同名草稿覆写正式文章 HTML。
  (defun hhb/blog--isolate-draft-public-path (orig-fn post-filename)
    (let ((rel-path (funcall orig-fn post-filename)))
      (if (and post-filename
               (file-in-directory-p post-filename org-static-blog-drafts-directory))
          (concat "drafts-preview/" rel-path)
        rel-path)))

  (advice-add 'org-static-blog-get-post-public-path :around
              #'hhb/blog--isolate-draft-public-path)

  ;; === HTML 模板热加载（使用根相对路径 /...，兼容根目录、子目录及 drafts-preview/）===
  (defun hhb/blog--read-template (name fallback)
    (let ((path (expand-file-name name (expand-file-name "templates/" hhb/blog-dir))))
      (if (file-readable-p path)
          (with-temp-buffer (insert-file-contents path) (buffer-string))
        fallback)))

  (defun hhb/blog--load-templates (&rest _)
    (setq org-static-blog-page-header
          (hhb/blog--read-template
           "header.html"
           "<meta name=\"author\" content=\"fourierlisp\">
            <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">
            <link href=\"/static/style.css\" rel=\"stylesheet\" type=\"text/css\" />")

          org-static-blog-page-preamble
          (hhb/blog--read-template
           "preamble.html"
           (format "<header>
                      <a class=\"site-title\" href=\"/index.html\">%s</a>
                      <nav>
                        <a href=\"/index.html\">首页</a>
                        <a href=\"/archive.html\">归档</a>
                        <a href=\"/tags.html\">标签</a>
                      </nav>
                    </header>"
                   org-static-blog-publish-title))

          org-static-blog-page-postamble
          (hhb/blog--read-template
           "postamble.html"
           "<footer>
              <p>Built with Emacs &amp; <a href=\"https://github.com/bastibe/org-static-blog\">org-static-blog</a>.</p>
            </footer>")))

  (hhb/blog--load-templates)
  (advice-add 'org-static-blog-publish :before #'hhb/blog--load-templates)
  (advice-add 'org-static-blog-publish-file :before #'hhb/blog--load-templates)

  ;; === 仅在博客渲染时修正图片链接为根路径 /images/...（兼容多层 ../、单双引号及 img/a/svg）===
  (defun hhb/blog--fix-image-path (text backend _info)
    (if (eq backend 'org-static-blog-post-bare)
        (replace-regexp-in-string
         "\\(src\\|href\\|data\\)=\\([\"']\\)\\(?:\\.\\./\\)+images/"
         "\\1=\\2/images/"
         text t)
      text))

  ;; === 隔离博客专属导出选项（零全局污染）===
  (defun hhb/blog--render-around (orig-fn &rest args)
    (let ((org-export-default-language "zh-CN")
          (org-export-with-toc nil)
          (org-export-with-section-numbers nil)
          (org-html-htmlize-output-type 'css)   ;; 纯 CSS 语法高亮，支持暗黑模式
          (org-html-html5-fancy t)              ;; 语义化 <figure>/<figcaption> 等标签
          (org-html-self-link-headlines t)      ;; 标题自带锚点链接
          (org-html-prefer-user-labels t)       ;; 优先使用 #+NAME/CUSTOM_ID
          (org-export-filter-link-functions
           (cons #'hhb/blog--fix-image-path org-export-filter-link-functions)))
      (apply orig-fn args)))

  (advice-add 'org-static-blog-render-post-content :around #'hhb/blog--render-around))

;;; ====================================================================
;;; 2. 博客专属 org-download 归档规则（posts 与 drafts 图片空间完全隔离）
;;; ====================================================================
(defvar-local hhb/blog--org-download-active nil
  "标记当前 Buffer 是否应用了博客专属 org-download 局部设置.")

(defun hhb/blog-setup-org-download ()
  "在 posts/ 或 drafts/ 中写作时，自动隔离配置 org-download 存图目录.
- posts/foo.org  -> ../images/foo/
- drafts/foo.org -> ../images/drafts/foo/"
  (when (derived-mode-p 'org-mode)
    (let* ((file (buffer-file-name))
           (posts-dir (expand-file-name "posts/" hhb/blog-dir))
           (drafts-dir (expand-file-name "drafts/" hhb/blog-dir))
           (is-draft (and file (file-in-directory-p file drafts-dir)))
           (base-dir (cond
                      ((and file (file-in-directory-p file posts-dir)) posts-dir)
                      (is-draft drafts-dir))))
      (if base-dir
          (let* ((true-file (file-truename file))
                 (rel (file-name-sans-extension
                       (file-relative-name true-file (file-truename base-dir))))
                 (img-subpath (if is-draft (concat "drafts/" rel) rel))
                 (target-dir (expand-file-name
                              img-subpath
                              (file-truename (expand-file-name "images/" hhb/blog-dir)))))
            (setq-local hhb/blog--org-download-active t
                        org-download-method 'directory
                        org-download-heading-lvl nil
                        org-download-image-dir
                        (file-relative-name target-dir (file-name-directory true-file))))
        (when hhb/blog--org-download-active
          (kill-local-variable 'hhb/blog--org-download-active)
          (kill-local-variable 'org-download-method)
          (kill-local-variable 'org-download-heading-lvl)
          (kill-local-variable 'org-download-image-dir))))))

(add-hook 'org-mode-hook #'hhb/blog-setup-org-download)
(add-hook 'after-save-hook #'hhb/blog-setup-org-download)

;;; ====================================================================
;;; 3. 工作流工具：草稿安全转正 / 本地预览 / 孤儿图片清理
;;; ====================================================================
(defun hhb/blog-promote-draft ()
  "将当前草稿安全转正至 posts/，自动拦截重名冲突、迁移图片并清理草稿预览 HTML."
  (interactive)
  (require 'org-static-blog)
  (let* ((src-file (buffer-file-name))
         (drafts-dir (expand-file-name "drafts/" hhb/blog-dir))
         (posts-dir (expand-file-name "posts/" hhb/blog-dir)))
    (unless (and src-file (file-in-directory-p src-file drafts-dir))
      (user-error "当前 Buffer 不是 ~/blog/drafts/ 中的草稿文件"))
    (when (buffer-modified-p)
      (save-buffer))
    (let* ((true-src (file-truename src-file))
           (rel-org (file-relative-name true-src (file-truename drafts-dir)))
           (rel-base (file-name-sans-extension rel-org))
           (dst-file (expand-file-name rel-org posts-dir))
           (src-img-dir (expand-file-name (concat "images/drafts/" rel-base) hhb/blog-dir))
           (dst-img-dir (expand-file-name (concat "images/" rel-base) hhb/blog-dir))
           (old-preview (org-static-blog-matching-publish-filename true-src)))
      ;; 冲突前置拦截：宁可中止，绝不覆盖已有文章或图片
      (when (file-exists-p dst-file)
        (user-error "目标文章已存在，已中止转正（请先重命名草稿）：%s" dst-file))
      (when (and (file-directory-p src-img-dir) (file-exists-p dst-img-dir))
        (user-error "目标图片目录已存在，已中止转正：%s" dst-img-dir))
      ;; 1. 迁移草稿专属图片目录并同步更新正文中的图片链接
      (when (file-directory-p src-img-dir)
        (make-directory (file-name-directory dst-img-dir) t)
        (rename-file src-img-dir dst-img-dir)
        (save-excursion
          (goto-char (point-min))
          (let ((case-fold-search nil)
                (old-ref (concat "images/drafts/" rel-base "/"))
                (new-ref (concat "images/" rel-base "/")))
            (while (search-forward old-ref nil t)
              (replace-match new-ref t t))))
        (save-buffer))
      ;; 2. 移动 Org 文件到 posts/ 并更新当前 Buffer 关联与 org-download 设置
      (make-directory (file-name-directory dst-file) t)
      (rename-file src-file dst-file)
      (set-visited-file-name dst-file t t)
      (hhb/blog-setup-org-download)
      ;; 3. 清理旧的草稿预览 HTML
      (when (file-exists-p old-preview)
        (delete-file old-preview))
      (message "草稿已安全转正至 %s，可执行 M-x hhb/blog-preview 发布。"
               (file-relative-name dst-file hhb/blog-dir)))))

(defun hhb/blog-preview (&optional force)
  "保存博客修改、发布站点并在 127.0.0.1:8000 启动本地预览服务.
当前位于某篇文章或草稿 Buffer 时直接打开该页面，否则打开首页。
传入前缀参数 FORCE（C-u）时强制全站重新渲染."
  (interactive "P")
  (require 'org-static-blog)
  (save-some-buffers
   nil
   (lambda ()
     (and buffer-file-name
          (file-in-directory-p buffer-file-name hhb/blog-dir))))
  (org-static-blog-publish (and force t))
  (unless (process-live-p (get-process "blog-http-server"))
    (let ((python (or (executable-find "python3") (executable-find "python"))))
      (unless python
        (user-error "未找到 python3/python，无法启动本地预览服务"))
      (let ((default-directory hhb/blog-dir))
        (start-process "blog-http-server" "*blog-preview*"
                       python "-m" "http.server"
                       "--bind" "127.0.0.1" "8000"))))
  (let* ((cur-file (buffer-file-name))
         (posts-dir (expand-file-name "posts/" hhb/blog-dir))
         (drafts-dir (expand-file-name "drafts/" hhb/blog-dir))
         (url (if (and cur-file
                       (or (file-in-directory-p cur-file posts-dir)
                           (file-in-directory-p cur-file drafts-dir)))
                  (concat "http://127.0.0.1:8000/"
                          (org-static-blog-get-post-public-path cur-file))
                "http://127.0.0.1:8000/")))
    (browse-url url)))

(defun hhb/blog--collect-source-files ()
  "收集所有手写博客源文件（文章、草稿、模板、CSS），排除自动生成的 HTML."
  (let* ((case-fold-search t)
         (posts-dir (expand-file-name "posts/" hhb/blog-dir))
         (drafts-dir (expand-file-name "drafts/" hhb/blog-dir))
         (tpl-dir (expand-file-name "templates/" hhb/blog-dir))
         (static-dir (expand-file-name "static/" hhb/blog-dir))
         (specs `((,posts-dir  . "\\.org\\'")
                  (,drafts-dir . "\\.org\\'")
                  (,tpl-dir    . "\\.\\(html\\|org\\)\\'")
                  (,static-dir . "\\.css\\'")))
         (files '()))
    (dolist (spec specs)
      (when (file-directory-p (car spec))
        (dolist (f (directory-files-recursively (car spec) (cdr spec)))
          (push (file-truename f) files))))
    (dolist (buf (buffer-list))
      (when-let* ((f (buffer-file-name buf)))
        (let ((tf (file-truename f)))
          (when (cl-some (lambda (spec)
                           (and (file-in-directory-p tf (car spec))
                                (string-match-p (cdr spec) tf)))
                         specs)
            (push tf files)))))
    (delete-dups files)))

(defun hhb/blog-clean-unused-images (&optional dry-run)
  "扫描 ~/blog/images/，找出未被任何源文件引用的图片，先列出清单再确认移至回收站.
传入前缀参数 DRY-RUN（C-u）时仅扫描并展示清单，不执行任何清理操作."
  (interactive "P")
  (require 'cl-lib)
  (let* ((img-dir (file-truename (expand-file-name "images/" hhb/blog-dir)))
         (source-files (hhb/blog--collect-source-files))
         (all-content
          (mapconcat (lambda (f)
                       (with-temp-buffer
                         (if-let* ((buf (find-buffer-visiting f)))
                             (insert-buffer-substring buf)
                           (insert-file-contents f))
                         (buffer-string)))
                     source-files "\n"))
         (all-images
          (let ((case-fold-search t))
            (when (file-directory-p img-dir)
              (directory-files-recursively
               img-dir "\\.\\(png\\|jpe?g\\|gif\\|webp\\|svg\\)\\'"))))
         (unused '()))
    (let ((case-fold-search nil))
      (dolist (img all-images)
        (let ((rel-name (file-relative-name img img-dir)))
          (unless (string-match-p
                   (regexp-quote (concat "images/" rel-name))
                   all-content)
            (push img unused)))))
    (setq unused (nreverse unused))
    (if (null unused)
        (message "目录非常干净，没有未使用的孤儿图片！")
      (let ((total (length unused)))
        (with-help-window "*Blog Unused Images*"
          (princ (format "共发现 %d 张疑似未引用图片%s：\n\n"
                         total (if dry-run "（Dry Run 模式，未执行任何删除）" "")))
          (dolist (img unused)
            (princ (format "  - %s\n" (file-relative-name img hhb/blog-dir)))))
        (if dry-run
            (message "[Dry Run] 共发现 %d 张疑似未引用图片，详见 *Blog Unused Images*。" total)
          (when (y-or-n-p (format "共发现 %d 张未引用图片（详见列表），是否开始逐一确认移至回收站? " total))
            (let ((idx 0))
              (dolist (img unused)
                (setq idx (1+ idx))
                (let ((disp (file-relative-name img hhb/blog-dir)))
                  (when (y-or-n-p (format "[%d/%d] 将 %s 移至回收站? " idx total disp))
                    (move-file-to-trash img)
                    (message "已移至回收站: %s" disp)
                    (let ((parent (file-name-directory img)))
                      (when (and (not (file-equal-p parent img-dir))
                                 (directory-empty-p parent))
                        (delete-directory parent)))))))))))))

(provide 'init-org-blog)
;;; init-org-blog.el ends here
