;;; init-treesitter.el --- Enable Tree-sitter major modes -*- lexical-binding: t -*-
;;; Commentary:
;;
;; 面向 Emacs 30.1+，沿用 Purcell 的“被动检测”理念：不在启动时自动拉源码编译。
;; 请在 init.el 中将本模块放在所有具体语言模块之后加载。
;;
;; 语法库获取方式：
;; 从 https://github.com/emacs-tree-sitter/tree-sitter-langs 下载预编译库，
;; 重命名为 libtree-sitter-<lang>.{so,dylib,dll} 后放入 ~/.emacs.d/tree-sitter/
;; （或手动执行 M-x treesit-install-language-grammar）。
;;
;;; Code:

(eval-when-compile
  (require 'treesit))

(use-package treesit
  :ensure nil
  :when (treesit-available-p)
  :demand t
  :custom
  (treesit-font-lock-level 4)
  :preface
  (defun hhb/treesit-grammars-ready-p (grammars)
    "检查 GRAMMARS（单个符号或列表）是否已全部就绪。"
    (seq-every-p (lambda (g) (treesit-ready-p g t))
                 (ensure-list grammars)))

  (defun hhb/treesit-remap-mode (non-ts-mode ts-mode grammars)
    "当 TS-MODE 存在且 GRAMMARS 全部就绪时，将 NON-TS-MODE 重映射到 TS-MODE。"
    (when (and (fboundp ts-mode)
               (hhb/treesit-grammars-ready-p grammars))
      (add-to-list 'major-mode-remap-alist (cons non-ts-mode ts-mode))))

  (defun hhb/treesit-register-auto-mode (regexp ts-mode grammars)
    "当 TS-MODE 存在且 GRAMMARS 全部就绪时，将 REGEXP 关联到 TS-MODE。"
    (when (and (fboundp ts-mode)
               (hhb/treesit-grammars-ready-p grammars))
      (add-to-list 'auto-mode-alist (cons regexp ts-mode))))

  (defun hhb/treesit-auto-discover-remaps ()
    "扫描动态库目录，自动为 1 对 1 命名的语言建立 *-mode -> *-ts-mode 映射。"
    (let* ((grammar-to-mode-prefix '(("c-sharp"    . "csharp")
                                     ("cpp"        . "c++")
                                     ("gomod"      . "go-mod")
                                     ("javascript" . "js")))
           (lib-re (concat "\\`\\(?:lib\\)?tree-sitter-\\(.+?\\)"
                           (regexp-opt dynamic-library-suffixes)
                           "\\'")))
      (dolist (dir (cons (expand-file-name "tree-sitter" user-emacs-directory)
                         treesit-extra-load-path))
        (when (file-directory-p dir)
          (dolist (file (directory-files dir nil lib-re))
            (when (string-match lib-re file)
              (let* ((lang-name (match-string 1 file))
                     (prefix (or (cdr (assoc-string lang-name grammar-to-mode-prefix))
                                 lang-name)))
                (hhb/treesit-remap-mode (intern (concat prefix "-mode"))
                                        (intern (concat prefix "-ts-mode"))
                                        (intern lang-name)))))))))
  :config
  ;; 1. 自动发现：扫描 ~/.emacs.d/tree-sitter/ 与 treesit-extra-load-path
  (hhb/treesit-auto-discover-remaps)

  ;; 2. 显式补充：处理无法靠“文件名拼模式名”推导出来的非对称映射
  (dolist (spec `((sh-mode            bash-ts-mode          bash)
                  ,(if (and (fboundp 'mhtml-ts-mode)
                            (hhb/treesit-grammars-ready-p '(html css javascript)))
                       '(mhtml-mode   mhtml-ts-mode         (html css javascript))
                     '(mhtml-mode     html-ts-mode          html))
                  (javascript-mode    js-ts-mode            javascript)
                  (js2-mode           js-ts-mode            javascript)
                  (js-json-mode       json-ts-mode          json)
                  (c-or-c++-mode      c-or-c++-ts-mode      (c cpp))
                  (clojurescript-mode clojurescript-ts-mode clojure)))
    (apply #'hhb/treesit-remap-mode spec))

  ;; 3. 后缀关联：为 Emacs 30.1+ 内置但无对应非 ts 旧模式的语言补全 auto-mode-alist
  (dolist (spec '(("\\.ts\\'"                       typescript-ts-mode typescript)
                  ("\\.tsx\\'"                      tsx-ts-mode        (tsx typescript))
                  ("\\.ya?ml\\'"                    yaml-ts-mode       yaml)
                  ("\\.toml\\'"                     toml-ts-mode       toml)
                  ("\\(?:Dockerfile\\(?:\\..*\\)?\\|\\.[Dd]ockerfile\\)\\'"
                                                    dockerfile-ts-mode dockerfile)
                  ("\\.go\\'"                       go-ts-mode         go)
                  ("/go\\.mod\\'"                   go-mod-ts-mode     gomod)
                  ("\\.rs\\'"                       rust-ts-mode       rust)
                  ("\\.lua\\'"                      lua-ts-mode        lua)
                  ("\\(?:CMakeLists\\.txt\\|\\.cmake\\)\\'"
                                                    cmake-ts-mode      cmake)))
    (apply #'hhb/treesit-register-auto-mode spec)))

(provide 'init-treesitter)
;;; init-treesitter.el ends here
