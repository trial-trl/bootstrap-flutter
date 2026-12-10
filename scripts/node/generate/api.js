// Generates the Dart client of an API (`api/generated/<name>`) from its spec
// in `api/spec` with openapi-generator (`dart-dio`, built_value), as in the
// other TRIAL apps. Plain Node (no shell commands), so it runs on Windows too.
//
// Options: --name=<package> (default api_client), --api=<spec file name>
// (default api), --force (regenerates even when the spec did not change).
// `API_OPENAPI=<path>` copies that spec over `api/spec/<spec>` first.
const execSync = require('child_process').execSync
const fs = require('fs')
const path = require('path')

const params = {}
for (const arg of process.argv.slice(2)) {
  const [key, value] = arg.replace(/^--/, '').split('=')
  params[key] = value ?? true
}

const force = params.force === true || params.f === true

const cwd = process.cwd()
const baseDir = 'api/generated'
const baseApis = 'api/spec'
const tmpDir = path.join(cwd, '.api-generated')

const name = params.name || 'api_client'
const specName = (params.api || 'api').split('.').shift()
const spec = ['.json', '.yaml', '.yml']
  .map((extension) => `${specName}${extension}`)
  .find((file) => fs.existsSync(path.join(cwd, baseApis, file)))

if (!spec) {
  console.log(`${path.join(baseApis, specName)}.(json|yaml) does not exist. Skipping...`)
  process.exit(0)
}

const api = path.join(cwd, baseApis, spec).replace(/\\/g, '/')
const outDir = path.join(cwd, baseDir, name).replace(/\\/g, '/')
const toSpec = path.join(outDir, spec)

const source = process.env.API_OPENAPI

if (source) {
  if (!fs.existsSync(source)) {
    console.error(`API_OPENAPI: ${source} not found`)
    process.exit(1)
  }
  if (!sameContent(source, api)) {
    fs.copyFileSync(source, api)
    console.log(`${api} synced from ${source}: commit it with the change`)
  }
}

if (!force && fs.existsSync(toSpec) && sameContent(toSpec, api)) {
  console.log(`${outDir} is up-to-date with ${api}. Skipping...`)
  process.exit(0)
}

console.log(`${api} changed. Regenerating ${outDir} ...`)

// the package is rebuilt from scratch, so a model removed from the spec goes
fs.rmSync(tmpDir, { recursive: true, force: true })
fs.rmSync(outDir, { recursive: true, force: true })

// a value of an enum that the client does not know yet (added to the API
// after this build) reads as `unknownDefaultOpenApi` instead of failing the
// whole response
const properties = [
  'legacyDiscriminatorBehavior=false',
  `pubName=${name}`,
  `pubLibrary=${name}`,
  'enumUnknownDefaultCase=true',
].join(',')

execSync(
  `yarn openapi-generator-cli generate --enable-post-process-file -i ${api} -g dart-dio -o .api-generated --additional-properties=${properties} --global-property skipFormModel=false`,
  {
    stdio: 'inherit',
    env: {
      ...process.env,
      DART_POST_PROCESS_FILE: `node ${path
        .join(cwd, 'scripts/node/generate/apiPostProcess.js')
        .replace(/\\/g, '/')}`,
    },
  },
)

for (const entry of ['.openapi-generator', 'lib', 'doc', 'README.md', 'pubspec.yaml', 'analysis_options.yaml']) {
  const from = path.join(tmpDir, entry)
  if (fs.existsSync(from)) {
    fs.cpSync(from, path.join(outDir, entry), { recursive: true })
  }
}

fs.rmSync(tmpDir, { recursive: true, force: true })

fs.copyFileSync(api, toSpec)

function sameContent(a, b) {
  return fs.existsSync(b) && fs.readFileSync(a).equals(fs.readFileSync(b))
}
