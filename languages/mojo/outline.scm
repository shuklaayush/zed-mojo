(decorator) @annotation

(class_definition
  "struct" @context
  name: (identifier) @name) @item

(trait_definition
  "trait" @context
  name: (identifier) @name) @item

(extension_definition
  "__extension" @context
  name: (_) @name) @item

(function_definition
  ["async" "__async"]? @context
  "def" @context
  name: (identifier) @name) @item

(mlir_region
  "__mlir_region" @context
  name: (identifier) @name) @item

(assignment
  "comptime" @context
  left: (identifier) @name) @item

(enum_definition
  ["enum" "union" "__enum" "__union"] @context
  name: (identifier) @name) @item

(enum_case name: (identifier) @name) @item
