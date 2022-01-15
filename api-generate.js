const execSync = require("child_process").execSync;

const args = process.argv.slice(2);
const params = {};

args.forEach((a) => {
  const nameValue = a.split("=");
  params[nameValue[0].replace("--", "")] = nameValue[1];
});

const api = params["api"] || "api.yaml";
const apiName = api.split('.').shift()
const name = params["name"] || (apiName !== 'api' ? apiName : "openapi");
const generateTest = params["test"] ? params["test"] === 'yes' : true

console.log(apiName, name, generateTest)

execSync(`rimraf lib/${name}/ doc/${name}/`, {
  stdio: [0, 1, 2],
});

execSync(
  `yarn api generate -i ${api} -g dart -o .api-generated --additional-properties=legacyDiscriminatorBehavior=false,pubName=${name},pubLibrary=${name}`,
  { stdio: [0, 1, 2] }
);

execSync(
  `copyfiles -u 1 .api-generated/.openapi-generator/**/* ./ && copyfiles -u 1 .api-generated/lib/**/* ./lib/${name} && copyfiles -u 1 .api-generated/README.md .api-generated/pubspec.yaml ./lib/${name} && copyfiles -u 2 .api-generated/doc/**/* ./doc/${name}`,
  { stdio: [0, 1, 2] }
);

if (generateTest) {
  execSync(`copyfiles -s -u 2 .api-generated/test/**/* ./test/${name}`, { stdio: [0, 1, 2] });
}

execSync(`cd lib/${name} && flutter pub get`, { stdio: [0, 1, 2] });

execSync("rimraf .api-generated/", { stdio: [0, 1, 2] });
