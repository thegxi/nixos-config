# 极简 KDL 生成器: 把 Nix 数据渲染为 niri 的 config.kdl 文本。
#
# 数据约定(见 settings.nix):
#   - attrset       -> 块 { ... }
#   - list          -> 同名节点重复出现
#   - true / null   -> 裸键(flag / 无值动作)
#   - false         -> key false
#   - string/number -> "字符串" / 数字
#   - props {k=v;}  -> 属性节点: name k=v ...
#   - raw "…"       -> r#"…"# 原始字符串(正则等, 免转义)
#   - binds / window-rules / outputs 由专门的渲染逻辑处理
{
  lib,
}: let
  inherit (lib) isAttrs isList isString isInt isFloat concatStringsSep concatMapStrings attrNames;

  # 注意: lib.concatMap 在顶层被别的定义覆盖、不做 flatten, 这里固定用 builtins 的
  concatMap = builtins.concatMap;

  # 转义 KDL 字符串
  escapeString = s: builtins.replaceStrings ["\\" "\""] ["\\\\" "\\\""] s;

  # r#"..."# 原始字符串
  rawString = s: ''r#"${builtins.replaceStrings ["\"#"] ["\\\"#"] s}"#'';

  quoteString = s: ''"${escapeString s}"'';

  # 标量 -> KDL 值文本(不含前导空格)
  # bare=true 时 true/null 渲染为裸键; 部分块(如 window-rule)要求显式 true
  scalarValue = bare: value:
    if value ? _raw then rawString value._raw
    else if value == null || (bare && value == true) then ""
    else if value == false then "false"
    else if value == true then "true"
    else if isString value then quoteString value
    else if isInt value || isFloat value then toString value
    else abort "niri-kdl: 不支持的标量值: ${builtins.toJSON value}";

  # 属性值: 与标量不同, true/false/null 必须写出 true/false/null
  propValue = value:
    if value ? _raw then rawString value._raw
    else if value == null then "null"
    else if value == true then "true"
    else if value == false then "false"
    else if isString value then quoteString value
    else if isInt value || isFloat value then toString value
    else abort "niri-kdl: 不支持的属性值: ${builtins.toJSON value}";

  # 属性列表: " k1=v1 k2=v2"(跳过 _props 标记)
  propList = attrs:
    concatMapStrings (k: " ${k}=${propValue attrs.${k}}") (builtins.filter (k: k != "_props") (attrNames attrs));

  # 子节点渲染, 返回行列表
  renderLines = bare: indent: attrs:
    concatMap (name: renderNode bare indent name attrs.${name}) (attrNames attrs);

  # 渲染单个节点, 返回行列表
  renderNode = bare: indent: name: value:
    if value ? _raw then
      [(indent + name + " " + rawString value._raw)]
    else if isList value then
      concatMap (v: renderNode bare indent name v) value
    else if isAttrs value then
      if value ? _props then
        [(indent + name + propList value)]
      else if value == {} then
        [(indent + name + " { }")]
      else
        [(indent + name + " {")]
        ++ renderLines bare (indent + "    ") value
        ++ [(indent + "}")]
    else let
      v = scalarValue bare value;
    in
      [(indent + name + (if v == "" then "" else " " + v))];

  # output "NAME" { ... }
  renderOutputs = indent: outputs:
    concatMap
    (name: let
      settings = outputs.${name};
    in
      [(indent + ''output "${escapeString name}" {'')]
      ++ renderLines true (indent + "    ") settings
      ++ [(indent + "}")])
    (attrNames outputs);

  # window-rule { match …; match …; 其他属性 … }
  # window-rule 内的布尔值要求显式 true/false, 因此 bare=false
  renderWindowRule = indent: rule: let
    matches = rule.matches or [];
    rest = builtins.removeAttrs rule ["matches"];
    matchLines = map (m: indent + "    match" + propList m) matches;
    restLines = renderLines false (indent + "    ") rest;
  in
    [(indent + "window-rule {")]
    ++ matchLines
    ++ restLines
    ++ [(indent + "}")];

  # 键位绑定: Mod+Return hotkey-overlay-title="…" { spawn "kitty"; }
  renderBind = indent: bind: let
    props = builtins.removeAttrs bind ["key" "action"];
    action = bind.action or {};
    actionValue = v:
      if isList v then
        concatMapStrings (x: " " + quoteString x) v
      else let
        s = scalarValue true v;
      in
        if s == "" then "" else " " + s;
    actions = concatMapStrings (a: a + actionValue action.${a} + "; ") (attrNames action);
  in
    indent + bind.key + propList props + " { " + actions + "}";

  # 顶层渲染
  render = attrs:
    concatStringsSep "\n" (
      concatMap (name: let
        value = attrs.${name};
      in
        if name == "binds" then
          ["binds {"] ++ map (renderBind "    ") value ++ ["}"]
        else if name == "window-rules" then
          concatMap (renderWindowRule "") value
        else if name == "outputs" then
          renderOutputs "" value
        else
          renderNode true "" name value)
      (attrNames attrs)
    )
    + "\n";
in {
  inherit render;
}
