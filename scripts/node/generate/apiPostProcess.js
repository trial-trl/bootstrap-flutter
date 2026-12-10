// Called by openapi-generator for each generated file
// (`DART_POST_PROCESS_FILE`): adds `toJson`/`fromJson` to the built_value
// models, as in the other TRIAL apps.
const fs = require("fs");

const file = process.argv[2];

const splitFilePath = file.replace(/\\/g, "/").split("/");

const last = splitFilePath.length - 1;
const filename = splitFilePath[last];
const parentFolder = splitFilePath[last - 1];

if (parentFolder === "model" && !filename.includes(".g.dart")) {
  let content = fs.readFileSync(file).toString();

  const classFileName = filename.replace(".dart", "");
  // enums (EnumClass) and abstract parents of allOf have no builder defaults
  const match = content.match(/^abstract class ([A-Za-z0-9_]+) implements/m);
  const className = match?.[1];

  if (
    className &&
    content.includes(`static void _defaults(${className}Builder b) => b;`) &&
    !content.includes("Map<String, dynamic> toJson()")
  ) {
    content = content.replace(
      `part '${classFileName}.g.dart';`,
      `import '../serializers.dart';

part '${classFileName}.g.dart';`
    );

    content = content.replace(
      `static void _defaults(${className}Builder b) => b;`,
      `static void _defaults(${className}Builder b) => b;

  Map<String, dynamic> toJson() {
    return standardSerializers.serializeWith(${className}.serializer, this)
        as Map<String, dynamic>;
  }

  static ${className}? fromJson(Map<String, dynamic> json) {
    return standardSerializers.deserializeWith(${className}.serializer, json);
  }`
    );

    fs.writeFileSync(file, content);
  }
}
