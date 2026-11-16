; extends

; Go html/template actions inside element text: {{ .User.Name }}, {{ if .X }}...{{ end }}
((text) @injection.content
  (#lua-match? @injection.content "{{")
  (#set! injection.language "gotmpl"))

; Template actions inside attribute values: <a href="{{ .URL }}">
((attribute_value) @injection.content
  (#lua-match? @injection.content "{{")
  (#set! injection.language "gotmpl"))
