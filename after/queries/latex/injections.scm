;; extends
;;
;; Inject markdown into LaTeX environments whose body is markdown.
;; THIS FILE IS THE AUTHORITATIVE, EARLY-REGISTERED INJECTION:
;; nvim loads it at startup (runtimepath), BEFORE any buffer opens, so the
;; query is present when the latex Tree-sitter tree is first built. (Relying on
;; the lazy-loaded render-markdown plugin config alone is racy — it registers
;; the query only when a tex buffer opens, which can be after the tree exists.)
;;
;; To render another environment as markdown, add its name to the #any-of?
;; list below. Environments NOT listed (scripture, description, tabular, ...)
;; stay plain LaTeX.

((generic_environment
   begin: (begin
     name: (curly_group_text
       text: (text) @_env)))
  @injection.content
  (#any-of? @_env "mdnotes" "markdown" "notes" "note" "commentary" "comment" "marginalia" "remark")
  (#set! injection.language "markdown")
  (#set! injection.include-children)
  (#offset! @injection.content 1 0 -1 0))
