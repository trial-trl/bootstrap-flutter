// Renames the project: the title shown to the user, the id of the app in the
// stores and systems, and the slug of the executable and packages, in every
// platform, in scripts/project.sh, in the msix_config and in the appName of
// the translations. Reads the current values from scripts/project.sh, so it
// can run again later.
//   yarn rename "<Title>" <com.company.app> [slug]
// The slug defaults to the last part of the id (`com.trialent.meuapp` -> `meuapp`).
const fs = require('fs')
const path = require('path')

const [title, id, slugArg] = process.argv.slice(2)

if (!title || !id || !/^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$/.test(id)) {
  console.error('Usage: yarn rename "<Title>" <com.company.app> [slug]')
  console.error('The id: lowercase segments separated by dots (Android rules).')
  process.exit(1)
}

const slug = slugArg || id.split('.').pop().replace(/_/g, '-')
if (!/^[a-z][a-z0-9-]*$/.test(slug)) {
  console.error(`Invalid slug "${slug}": lowercase letters, digits and dashes`)
  process.exit(1)
}

const root = path.join(__dirname, '../..')
const file = (p) => path.join(root, p)
const read = (p) => fs.readFileSync(file(p), 'utf8')

const project = read('scripts/project.sh')
const current = (name) => new RegExp(`^${name}="([^"]*)"`, 'm').exec(project)[1]
const old = { title: current('APP_TITLE'), id: current('APP_ID'), slug: current('APP_SLUG') }

const escape = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
const xml = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/"/g, '&quot;')
const c = (s) => s.replace(/\\/g, '\\\\').replace(/"/g, '\\"')

// edit: <file>, [[pattern, replacement]...]; every pattern must match
function edit(p, rules) {
  let content = read(p)
  for (const [pattern, replacement] of rules) {
    if (!pattern.test(content)) {
      console.error(`${p}: ${pattern} not found`)
      process.exit(1)
    }
    pattern.lastIndex = 0
    content = content.replace(pattern, replacement)
  }
  fs.writeFileSync(file(p), content)
  console.log(`  ${p}`)
}

const oldId = escape(old.id)
const oldTitle = escape(old.title)
const oldSlug = escape(old.slug)

console.log(`${old.title} (${old.id}, ${old.slug}) -> ${title} (${id}, ${slug})`)

edit('scripts/project.sh', [
  [/^APP_SLUG=".*"/m, `APP_SLUG="${slug}"`],
  [/^APP_ID=".*"/m, `APP_ID="${id}"`],
  [/^APP_TITLE=".*"/m, `APP_TITLE="${title.replace(/"/g, '\\"')}"`],
])

// Android: the id, the package of the activity and its folder, the label
edit('android/app/build.gradle.kts', [
  [new RegExp(`namespace = "${oldId}"`), `namespace = "${id}"`],
  [new RegExp(`applicationId = "${oldId}"`), `applicationId = "${id}"`],
])
const kotlin = (appId) => `android/app/src/main/kotlin/${appId.replace(/\./g, '/')}`
const activity = `${kotlin(old.id)}/MainActivity.kt`
edit(activity, [[new RegExp(`^package ${oldId}$`, 'm'), `package ${id}`]])
if (old.id !== id) {
  fs.mkdirSync(file(kotlin(id)), { recursive: true })
  fs.renameSync(file(activity), file(`${kotlin(id)}/MainActivity.kt`))
  // the empty folders of the old package
  let dir = file(kotlin(old.id))
  while (dir !== file('android/app/src/main/kotlin') && fs.readdirSync(dir).length === 0) {
    fs.rmdirSync(dir)
    dir = path.dirname(dir)
  }
}
edit('android/app/src/main/AndroidManifest.xml', [
  [new RegExp(`android:label="${escape(xml(old.title))}"`), `android:label="${xml(title)}"`],
])

// iOS and macOS
edit('ios/Runner.xcodeproj/project.pbxproj', [
  [new RegExp(`PRODUCT_BUNDLE_IDENTIFIER = ${oldId}(\\.RunnerTests)?;`, 'g'), (_, tests) => `PRODUCT_BUNDLE_IDENTIFIER = ${id}${tests || ''};`],
])
edit('ios/Runner/Info.plist', [
  [new RegExp(`(<key>CFBundleDisplayName</key>\\s*<string>)${escape(xml(old.title))}(</string>)`), `$1${xml(title)}$2`],
  [new RegExp(`(<key>CFBundleName</key>\\s*<string>)${oldSlug}(</string>)`), `$1${slug}$2`],
])
edit('ios/exportOptions.plist', [[new RegExp(oldId, 'g'), id]])
edit('macos/Runner.xcodeproj/project.pbxproj', [
  [new RegExp(`PRODUCT_BUNDLE_IDENTIFIER = ${oldId}\\.RunnerTests;`, 'g'), `PRODUCT_BUNDLE_IDENTIFIER = ${id}.RunnerTests;`],
])
edit('macos/Runner/Configs/AppInfo.xcconfig', [
  [new RegExp(`^PRODUCT_NAME = ${oldSlug}$`, 'm'), `PRODUCT_NAME = ${slug}`],
  [new RegExp(`^PRODUCT_BUNDLE_IDENTIFIER = ${oldId}$`, 'm'), `PRODUCT_BUNDLE_IDENTIFIER = ${id}`],
])

// Linux and Windows
edit('linux/CMakeLists.txt', [
  [new RegExp(`set\\(BINARY_NAME "${oldSlug}"\\)`), `set(BINARY_NAME "${slug}")`],
  [new RegExp(`set\\(APPLICATION_ID "${oldId}"\\)`), `set(APPLICATION_ID "${id}")`],
])
edit('linux/runner/my_application.cc', [
  [new RegExp(`_set_title\\((header_bar|window), "${escape(c(old.title))}"\\)`, 'g'), (_, w) => `_set_title(${w}, "${c(title)}")`],
])
edit('windows/CMakeLists.txt', [
  [new RegExp(`set\\(BINARY_NAME "${oldSlug}"\\)`), `set(BINARY_NAME "${slug}")`],
])
edit('windows/runner/main.cpp', [
  [new RegExp(`window\\.Create\\(L"${escape(c(old.title))}"`), `window.Create(L"${c(title)}"`],
])
edit('windows/runner/Runner.rc', [
  [new RegExp(`VALUE "(FileDescription|ProductName)", "${escape(c(old.title))}"`, 'g'), (_, k) => `VALUE "${k}", "${c(title)}"`],
  [new RegExp(`VALUE "InternalName", "${oldSlug}"`), `VALUE "InternalName", "${slug}"`],
  [new RegExp(`VALUE "OriginalFilename", "${oldSlug}\\.exe"`), `VALUE "OriginalFilename", "${slug}.exe"`],
])

// web
edit('web/index.html', [
  [new RegExp(`<title>${escape(xml(old.title))}</title>`), `<title>${xml(title)}</title>`],
  [new RegExp(`(apple-mobile-web-app-title" content=")${escape(xml(old.title))}"`), `$1${xml(title)}"`],
])
const manifest = JSON.parse(read('web/manifest.json'))
manifest.name = title
manifest.short_name = title
fs.writeFileSync(file('web/manifest.json'), `${JSON.stringify(manifest, null, 4)}\n`)
console.log('  web/manifest.json')

// the MSIX, the translations and fastlane
edit('pubspec.yaml', [
  [new RegExp(`^(  display_name: ).*$`, 'm'), `$1${title}`],
  [new RegExp(`^(  identity_name: )${oldId}$`, 'm'), `$1${id}`],
  [new RegExp(`^(  output_name: )${oldSlug}$`, 'm'), `$1${slug}`],
])
for (const dir of fs.readdirSync(file('localizations'))) {
  const p = `localizations/${dir}/common.json`
  if (!fs.existsSync(file(p))) continue
  const common = JSON.parse(read(p))
  common.appName = title
  fs.writeFileSync(file(p), `${JSON.stringify(common, null, 2)}\n`)
  console.log(`  ${p}`)
}
edit('fastlane/.env.default.example', [[/^PACKAGE_NAME=.*$/m, `PACKAGE_NAME=${id}`]])

console.log('Done. Run `yarn generate` (the appName of the translations) and review the diff.')
