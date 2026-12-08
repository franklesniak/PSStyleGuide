import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { execFileSync, spawnSync } from 'node:child_process';
import test from 'node:test';
import {
  LIMITS, readContract, validatePackagePair, foldParserTree, assertReviewedParserTree,
  loadYamlBindings, parseStrictYaml, validateWorkflowObject, readJsonBytes, main,
} from './Validate-WorkflowPolicy.mjs';

const directory = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(directory, '../..');
const contract = readContract();
await loadYamlBindings(contract);
const clone = value => structuredClone(value);
const step = (id, run) => ({ id, shell: 'pwsh', run });
const clearNodeOptions = 'Remove-Item Env:NODE_OPTIONS -ErrorAction SilentlyContinue -Confirm:$false -WhatIf:$false';
const repositoryArgument = '-ExpectedRepository $env:GITHUB_REPOSITORY';
const codeJob = final => ({
  if: "github.event_name != 'push' || github.event.deleted != true",
  'runs-on': 'ubuntu-24.04', 'timeout-minutes': 30, permissions: {},
  steps: [step('acquire', "Write-Output 'bootstrap fixture'"),
    step('verify-checkout-credentials', './.github/workflows/Test-CheckoutCredentials.ps1 ' + repositoryArgument),
    ...(final.id === 'generate_style_guide_artifacts' ? [] : [step('initialize-toolchain', './.github/workflows/Initialize-CiToolchain.ps1 ' + repositoryArgument + ' -WorkflowDependencies')]), final,
    ...(final.id === 'lint' ? [step('audit', clearNodeOptions + "\n& node ./.github/workflows/Check-NpmAudit.mjs --ci\nif ($LASTEXITCODE -ne 0) { throw 'Dependency audit did not pass.' }")] : [])],
});
const common = { name: 'Fixture', on: { push: null, pull_request: null }, permissions: {} };
const fixtures = {
  'ci-toolchain-downloads.yml': parseStrictYaml(fs.readFileSync(path.join(directory, 'ci-toolchain-downloads.yml')), LIMITS).value,
  'build.yml': parseStrictYaml(fs.readFileSync(path.join(directory, 'build.yml')), LIMITS).value,
  'markdownlint.yml': { ...clone(common), on: { ...clone(common.on), schedule: [{ cron: '17 6 * * 1' }] }, jobs: {
    policy: codeJob(step('validate', clearNodeOptions + "\n& node ./.github/workflows/Validate-WorkflowPolicy.mjs .github/workflows/build.yml .github/workflows/markdownlint.yml\nif ($LASTEXITCODE -ne 0) { throw 'Workflow policy validation failed.' }")),
    markdownlint: codeJob(step('lint', './.github/workflows/Invoke-MarkdownLint.ps1 ' + repositoryArgument)),
  } },
};

test('native downloads policy: every platform script is pinned independently and cannot add skips', () => {
  const file = 'ci-toolchain-downloads.yml';
  for (const [job, body] of Object.entries(fixtures[file].jobs)) {
    for (let index = 0; index < body.steps.length; index++) {
      const changed = clone(fixtures[file]);
      changed.jobs[job].steps[index].run += '\nexit 0\n';
      assert.throws(() => validateWorkflowObject(file, changed, contract), error => error.category === 'native-download-script');
    }
  }
  for (const [role, old, replacement] of [
    ['host', '7.6.5', '7.5.0'], ['host', '32eb8f6c', '00000000'],
    ['provision', '-IncludeRecoveryCompatibility', ''], ['native', '--archive-directory', '--skip'],
    ['native', '$objResult.skipped -ne 0', '$false'], ['native', '$objResult.failed -ne 0', '$false'],
  ]) {
    const changed = clone(fixtures[file]), step = changed.jobs.native_windows.steps.find(value => value.id === role);
    assert.ok(step.run.includes(old)); step.run = step.run.replaceAll(old, replacement);
    assert.throws(() => validateWorkflowObject(file, changed, contract), error => error.category === 'native-download-script');
  }
});

test('native downloads Windows host: fixed definitions load without initializer execution', () => {
  const host = fixtures['ci-toolchain-downloads.yml'].jobs.native_windows.steps.find(value => value.id === 'host').run;
  const start = host.indexOf('$strInitializerSource = '), end = host.indexOf('$strParent = [Environment]::GetFolderPath', start);
  assert.ok(start >= 0 && end > start);
  const selector = host.slice(start, end);
  const names = ['Assert-OrdinaryPath', 'Assert-WindowsWriter', 'New-PrivateDirectory'];
  const stub = "throw 'PREAMBLE MUST NOT RUN'\n" + names.map(name => `function ${name} { throw 'HELPER BODY MUST NOT RUN' }`).join('\n') +
    "\nfunction Unselected-Helper { throw 'OTHER BODY' }\nthrow 'MAIN MUST NOT RUN'\n";
  const cases = [
    { name: 'actual', source: fs.readFileSync(path.join(directory, 'Initialize-CiToolchain.ps1'), 'utf8'), success: true },
    { name: 'inert-unselected-statements', source: stub, success: true },
    { name: 'missing', source: stub.replace("function New-PrivateDirectory { throw 'HELPER BODY MUST NOT RUN' }", ''), success: false },
    { name: 'duplicate', source: stub + '\nfunction Assert-WindowsWriter { }', success: false },
    { name: 'case-duplicate', source: stub + '\nfunction assert-windowswriter { }', success: false },
    { name: 'wrong-case', source: stub.replace('function Assert-WindowsWriter', 'function assert-windowswriter'), success: false },
    { name: 'filter', source: stub.replace('function Assert-WindowsWriter', 'filter Assert-WindowsWriter'), success: false },
    { name: 'nested', source: stub.replace("function New-PrivateDirectory { throw 'HELPER BODY MUST NOT RUN' }", 'function Unrelated { function New-PrivateDirectory { } }'), success: false },
    { name: 'malformed', source: stub + '\nfunction Broken {', success: false },
  ];
  const temporary = fs.mkdtempSync(path.join(os.tmpdir(), 'a04-host-selection-'));
  try {
    for (const item of cases) {
      item.root = path.join(temporary, item.name);
      fs.mkdirSync(path.join(item.root, '.github', 'workflows'), { recursive: true });
      fs.writeFileSync(path.join(item.root, '.github', 'workflows', 'Initialize-CiToolchain.ps1'), item.source);
    }
    fs.writeFileSync(path.join(temporary, 'data.json'), JSON.stringify({ selector, cases }));
    const script = path.join(temporary, 'check.ps1');
    fs.writeFileSync(script, String.raw`[CmdletBinding()]
[OutputType([string])]
param()
$ErrorActionPreference = 'Stop'
$data = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'data.json') -Raw | ConvertFrom-Json
function Test-DefinitionSelection {
    [CmdletBinding()]
    [OutputType([string])]
    param($Case, $Data)
    Push-Location -LiteralPath $Case.root
    try {
        $accepted = $false
        try {
            . ([ScriptBlock]::Create($Data.selector))
            if ($arrInitializerFunctions.Count -ne 3) { throw 'Wrong definition count.' }
            foreach ($definition in $arrInitializerFunctions) {
                if ((Get-Command -Name $definition.Name -CommandType Function).ScriptBlock.Ast.Extent.Text -cne $definition.Extent.Text) {
                    throw 'Definition body differs from the parsed source.'
                }
            }
            if (Get-Command -Name Unselected-Helper -ErrorAction SilentlyContinue) { throw 'Unselected function loaded.' }
            $accepted = $true
        } catch {
            if ($Case.success -or $_.Exception.Message -notin @('Initializer helper source failed parsing.', 'Exact single top-level initializer helper required.')) { throw }
        }
        if ($accepted -ne $Case.success) { throw 'Unexpected selector disposition.' }
        return $Case.name
    } finally { Pop-Location }
}
$results = @($data.cases | ForEach-Object { Test-DefinitionSelection $_ $data })
ConvertTo-Json -InputObject $results -Compress
`);
    const env = { ...process.env };
    for (const name of Object.keys(env)) if (/^(?:NODE_OPTIONS|NODE_PATH|PSExecutionPolicyPreference|PYTHON.*|GH_TOKEN|GITHUB_TOKEN|GIT_.*)$/iu.test(name)) delete env[name];
    const result = spawnSync(process.platform === 'win32' ? 'pwsh.exe' : 'pwsh',
      ['-NoLogo', '-NoProfile', '-NonInteractive', '-File', script],
      { cwd: temporary, env, encoding: 'utf8', timeout: 30000, maxBuffer: 1048576, windowsHide: true });
    assert.equal(result.error, undefined); assert.equal(result.signal, null);
    assert.equal(result.status, 0, result.stderr); assert.equal(result.stderr, '');
    assert.deepEqual(JSON.parse(result.stdout), cases.map(item => item.name));
  } finally {
    assert.equal(path.dirname(path.resolve(temporary)), path.resolve(os.tmpdir()));
    assert.ok(path.basename(temporary).startsWith('a04-host-selection-'));
    fs.rmSync(temporary, { recursive: true });
  }
});

test('valid small workflow interfaces; build requires no Node installation', () => {
  for (const [file, value] of Object.entries(fixtures)) validateWorkflowObject(file, value, contract);
  assert.equal(fixtures['build.yml'].jobs[contract.roles.artifactVerifier].steps.length, 4);
});

test('FQ37 direct Node steps require exact sanitation and retain fixed command checks', () => {
  const mutations = [run => run.replace(clearNodeOptions + '\n', ''),
    run => run.replace(' -Confirm:$false', ''), run => run.replace(' -WhatIf:$false', ''),
    run => run.replace(clearNodeOptions, clearNodeOptions + '; Write-Output injected'),
    run => run.replace('& node ', '& node --inspect '), run => run.split('\n').slice(0, -1).join('\n')];
  for (const [jobName, stepId] of [['policy', 'validate'], ['markdownlint', 'audit']]) {
    for (const mutate of mutations) {
      const value = clone(fixtures['markdownlint.yml']);
      const candidate = value.jobs[jobName].steps.find(item => item.id === stepId);
      candidate.run = mutate(candidate.run);
      assert.throws(() => validateWorkflowObject('markdownlint.yml', value, contract), error => error.category === 'helper-call');
    }
  }
});

test('platform role mutations cannot supply their own policy expectations', () => {
  for (const [mode, category] of [['admission', 'generator-admission'],
    ['dependency', 'generator-dependencies'], ['job', 'isolation-jobs']]) {
    const value = clone(fixtures['build.yml']);
    const verifier = value.jobs[contract.roles.artifactVerifier];
    if (mode === 'admission') verifier.steps[0].run = verifier.steps[0].run.replace("'generator_linux_7'", "'generator_linux_other'");
    if (mode === 'dependency') verifier.needs[2] = 'generator_linux_other';
    if (mode === 'job') {
      value.jobs.generator_linux_other = value.jobs.generator_linux_7;
      delete value.jobs.generator_linux_7;
    }
    assert.throws(() => validateWorkflowObject('build.yml', value, contract), error => error.category === category);
  }
});

test('labels, comments, CRLF, whitespace and literal call quoting are harmless', () => {
  const value = clone(fixtures['markdownlint.yml']);
  value.name = 'New descriptive name';
  const credential = value.jobs.policy.steps[1];
  credential.name = 'Changed label';
  credential.run = "# A harmless comment\r\n  & './.github/workflows/Test-CheckoutCredentials.ps1'  " + repositoryArgument + '  \r\n';
  value.jobs.policy.steps[2].run = '& "./.github/workflows/Initialize-CiToolchain.ps1"   ' + repositoryArgument + ' -WorkflowDependencies';
  validateWorkflowObject('markdownlint.yml', value, contract);
});

test('hosted helper roles require the exact bare repository argument in its fixed position', () => {
  for (const [file, job, role] of [
    ['build.yml', contract.roles.artifactVerifier, 'verify-checkout-credentials'],
    ['build.yml', 'generator_linux_7', 'verify-checkout-credentials'],
    ['markdownlint.yml', 'policy', 'verify-checkout-credentials'],
    ['markdownlint.yml', 'policy', 'initialize-toolchain'],
    ['markdownlint.yml', 'markdownlint', 'verify-checkout-credentials'],
    ['markdownlint.yml', 'markdownlint', 'initialize-toolchain'],
    ['markdownlint.yml', 'markdownlint', 'lint'],
  ]) {
    const value = clone(fixtures[file]);
    validateWorkflowObject(file, value, contract);
    const candidate = value.jobs[job].steps.find(item => item.id === role);
    const [script, switches] = candidate.run.trim().split(' ' + repositoryArgument);
    assert.notEqual(switches, undefined);
    for (const [name, run] of [
      ['omitted argument', script + switches],
      ['misplaced argument', switches ? script + switches + ' ' + repositoryArgument : repositoryArgument + ' ' + script],
      ['quoted flag', script + " '-ExpectedRepository' $env:GITHUB_REPOSITORY" + switches],
      ['single-quoted variable', script + " -ExpectedRepository '$env:GITHUB_REPOSITORY'" + switches],
      ['double-quoted variable', script + ' -ExpectedRepository "$env:GITHUB_REPOSITORY"' + switches],
      ['different variable', script + ' -ExpectedRepository $env:OTHER_REPOSITORY' + switches],
      ['literal slug', script + ' -ExpectedRepository sample-org/sample-repo' + switches],
      ['extra argument', script + ' ' + repositoryArgument + switches + ' extra'],
    ]) {
      candidate.run = run;
      assert.throws(() => validateWorkflowObject(file, value, contract),
        error => error.category === 'helper-call', `${file} ${job} ${role}: ${name}`);
    }
  }
});

test('other fixed helper calls reject the hosted repository argument', () => {
  const value = clone(fixtures['build.yml']);
  const artifact = value.jobs[contract.roles.artifactVerifier].steps[3];
  artifact.run = artifact.run.trimEnd() + ' ' + repositoryArgument;
  assert.throws(() => validateWorkflowObject('build.yml', value, contract), error => error.category === 'helper-call');
  for (const [job, role] of [['policy', 'validate'], ['markdownlint', 'audit']]) {
    const value = clone(fixtures['markdownlint.yml']);
    const candidate = value.jobs[job].steps.find(item => item.id === role);
    const lines = candidate.run.split('\n');
    lines[1] = lines[1].replace('& node ', '& node ' + repositoryArgument + ' ');
    candidate.run = lines.join('\n');
    assert.throws(() => validateWorkflowObject('markdownlint.yml', value, contract), error => error.category === 'helper-call');
  }
});

test('weekly audit can move to another valid time without a policy edit', () => {
  const value = clone(fixtures['markdownlint.yml']);
  for (const cron of ['0 0 * * 0', '59 23 * * 6', '35  12 * * 4']) {
    value.on.schedule = [{ cron }];
    validateWorkflowObject('markdownlint.yml', value, contract);
  }
});

const cases = JSON.parse(fs.readFileSync(path.join(directory, 'workflow-policy-cases.json'), 'utf8'));
assert.equal(cases.schema, 'StyleGuide.WorkflowPolicyCases.v3');
assert.ok(Array.isArray(cases.cases) && cases.cases.length > 0, 'Workflow mutation catalog must contain cases.');
for (const verifier of ['verify_generated_artifacts', 'verify']) {
  const selectedContract = { ...contract, roles: { artifactVerifier: verifier } };
  test(`valid common workflow with native check ${verifier}`, () => {
    const value = clone(fixtures['build.yml']);
    const job = value.jobs[contract.roles.artifactVerifier];
    delete value.jobs[contract.roles.artifactVerifier];
    value.jobs[verifier] = job;
    value.jobs.publish_committed_artifacts.needs = verifier;
    validateWorkflowObject('build.yml', value, selectedContract);
  });
  for (const item of cases.cases) test(`${verifier}: ${item.name}`, () => {
    const value = clone(fixtures[item.workflow]);
    if (item.workflow === 'build.yml') {
      const job = value.jobs[contract.roles.artifactVerifier];
      delete value.jobs[contract.roles.artifactVerifier];
      value.jobs[verifier] = job;
      value.jobs.publish_committed_artifacts.needs = verifier;
    }
    const keys = item.path.map(key => key === '$artifactVerifier' ? verifier : key);
    let target = value;
    for (const key of keys.slice(0, -1)) target = target[key];
    const leaf = keys.at(-1);
    if (item.operation === 'delete') delete target[leaf];
    else if (item.operation === 'set') target[leaf] = clone(item.value);
    else assert.fail('Unknown test operation');
    assert.throws(() => validateWorkflowObject(item.workflow, value, selectedContract), error => error.category === item.category);
  });
}

for (const [name, source] of [
  ['duplicate mapping keys', 'a: 1\na: 2\n'],
  ['aliases and anchors', 'a: &shared 1\nb: *shared\n'],
  ['explicit tags', 'a: !!str 1\n'],
  ['prototype keys', 'constructor: x\n'],
  ['merge keys', 'a:\n  <<: {x: 1}\n'],
  ['multiple documents', 'a: 1\n---\nb: 2\n'],
  ['non-string keys', '1: x\n'],
  ['invalid UTF8', Buffer.from([0xff])],
]) test('bounded YAML rejects ' + name, () => {
  assert.throws(() => parseStrictYaml(Buffer.isBuffer(source) ? source : Buffer.from(source), LIMITS));
});
test('bounded YAML rejects excessive size and depth', () => {
  assert.throws(() => parseStrictYaml(Buffer.alloc(LIMITS.maximumWorkflowBytes + 1), LIMITS), error => error.category === 'yaml-limit');
  assert.throws(() => parseStrictYaml(Buffer.from('['.repeat(40) + '0' + ']'.repeat(40)), LIMITS), error => error.category === 'yaml-limit');
});

test('bounded JSON rejects duplicate decoded member names without folding case or scopes', () => {
  for (const text of [
    String.raw`{"":1,"":2}`,
    String.raw`{"name":1,"na\u006de":2}`,
    String.raw`{"\"":1,"\u0022":2}`,
    String.raw`{"\\":1,"\u005c":2}`,
    String.raw`{"outer":{"id":1,"id":2}}`,
    String.raw`{"items":[{"id":1,"id":2}]}`,
  ]) {
    assert.throws(() => readJsonBytes(Buffer.from(text), 'fixture-json'), error => {
      assert.equal(error.category, 'fixture-json');
      assert.equal(error.message, 'fixture-json');
      return true;
    });
  }

  const text = String.raw`{"left":{"id":1},"right":{"id":2},"Name":3,"name":4,"items":[{"id":5},{"id":6}],"text":"\\\"id\\\":\\\\value"}`;
  const value = readJsonBytes(Buffer.from(text), 'fixture-json');
  assert.equal(value.Name, 3);
  assert.equal(value.name, 4);
  assert.deepEqual(value.left, { id: 1 });
  assert.deepEqual(value.right, { id: 2 });
  assert.throws(() => readJsonBytes(Buffer.from('{"broken":'), 'fixture-json'), error => error.category === 'fixture-json');
});

const manifest = JSON.parse(fs.readFileSync(path.join(directory, 'package.json')));
const lock = JSON.parse(fs.readFileSync(path.join(directory, 'package-lock.json')));
test('reviewed locked dependency updates do not need historical hashes or waiver fields', () => {
  const nextManifest = clone(manifest), nextLock = clone(lock);
  nextManifest.devDependencies.glob = '11.0.0';
  nextLock.packages[''].devDependencies.glob = '11.0.0';
  Object.assign(nextLock.packages['node_modules/glob'], {
    version: '11.0.0', resolved: 'https://registry.npmjs.org/glob/-/glob-11.0.0.tgz',
  });
  validatePackagePair(nextManifest, nextLock);
});
for (const [name, change, category] of [
  ['manifest mismatch', value => { value.packages[''].devDependencies.yaml = '0.0.0'; }, 'lock-manifest'],
  ['unlocked direct dependency', value => { delete value.packages['node_modules/yaml']; }, 'lock-direct-dependency'],
  ['missing integrity', value => { delete value.packages['node_modules/yaml'].integrity; }, 'lock-integrity'],
  ['arbitrary archive origin', value => { value.packages['node_modules/yaml'].resolved = 'https://example.test/yaml.tgz'; }, 'lock-integrity'],
  ['linked dependency', value => { value.packages['node_modules/yaml'].link = true; }, 'lock-integrity'],
  ['escaping package path', value => { value.packages['../escape'] = value.packages['node_modules/yaml']; }, 'lock-path'],
]) test('lock rejects ' + name, () => {
  const value = clone(lock); change(value);
  assert.throws(() => validatePackagePair(manifest, value), error => error.category === category);
});

function makeRepository(t, withParser = false) {
  const temporary = fs.mkdtempSync(path.join(os.tmpdir(), 'styleguide-workflow-policy-'));
  t.after(() => {
    assert.equal(path.dirname(path.resolve(temporary)), path.resolve(os.tmpdir()));
    assert.ok(path.basename(temporary).startsWith('styleguide-workflow-policy-'));
    fs.rmSync(temporary, { recursive: true, force: true });
  });
  const destination = path.join(temporary, '.github/workflows');
  fs.mkdirSync(destination, { recursive: true });
  for (const file of ['Validate-WorkflowPolicy.mjs', 'workflow-policy-contract.json', 'package.json', 'package-lock.json']) {
    fs.copyFileSync(path.join(directory, file), path.join(destination, file));
  }
  for (const file of ['package.json', 'package-lock.json']) fs.copyFileSync(path.join(root, file), path.join(temporary, file));
  for (const [file, value] of Object.entries(fixtures)) fs.writeFileSync(path.join(destination, file), JSON.stringify(value));
  if (withParser) fs.cpSync(path.join(directory, 'node_modules/yaml'), path.join(destination, 'node_modules/yaml'), { recursive: true });
  const run = (...args) => {
    const result = spawnSync(process.execPath, ['.github/workflows/Validate-WorkflowPolicy.mjs', ...args], { cwd: temporary, encoding: 'utf8', timeout: 30000, windowsHide: true });
    assert.equal(result.error, undefined);
    assert.equal(result.stderr, '');
    return { status: result.status, result: JSON.parse(result.stdout) };
  };
  return { temporary, destination, run };
}
const args = ['.github/workflows/build.yml', '.github/workflows/markdownlint.yml'];
test('built-in preflight works before parser installation; full validation fails closed', t => {
  const fixture = makeRepository(t);
  assert.equal(fixture.run('--preflight').result.success, true);
  assert.equal(fixture.run(...args).status, 1);
});

for (const [name, roles, category] of [
  ['missing verifier', {}, 'contract-roles'],
  ['extra role', { artifactVerifier: 'verify', publisher: 'other' }, 'contract-roles'],
  ['unknown check', { artifactVerifier: 'other' }, 'contract-roles'],
  ['expression', { artifactVerifier: '${{ github.job }}' }, 'contract-roles'],
  ['array', ['verify'], 'contract-roles'],
  ['null', null, 'contract-roles'],
]) test(`accepted contract rejects ${name} before parser installation`, t => {
  const fixture = makeRepository(t);
  fs.writeFileSync(path.join(fixture.destination, 'workflow-policy-contract.json'), JSON.stringify({ ...contract, roles }));
  const result = fixture.run('--preflight');
  assert.equal(result.status, 1);
  assert.equal(result.result.category, category);
});

test('accepted contract rejects duplicate verifier roles before parser installation', t => {
  const fixture = makeRepository(t);
  const source = JSON.stringify(contract).replace('"artifactVerifier":', '"artifactVerifier":"verify","artifactVerifier":');
  fs.writeFileSync(path.join(fixture.destination, 'workflow-policy-contract.json'), source);
  const result = fixture.run('--preflight');
  assert.equal(result.status, 1);
  assert.equal(result.result.category, 'contract-json');
});
for (const item of [
  { file: 'workflow-policy-contract.json', key: 'schema', category: 'contract-json' },
  { file: 'package.json', key: 'name', category: 'package-json', root: true },
  { file: 'package-lock.json', key: 'version', category: 'lock-json', root: true },
  { file: 'package.json', key: 'name', category: 'package-json' },
  { file: 'package-lock.json', key: 'version', category: 'lock-json' },
]) test(`built-in preflight rejects duplicate ${item.key} in ${item.root ? 'root ' : ''}${item.file}`, t => {
  const fixture = makeRepository(t);
  const directory = item.root ? fixture.temporary : fixture.destination;
  const file = path.join(directory, item.file);
  const source = fs.readFileSync(file, 'utf8').trimStart();
  assert.equal(source[0], '{');
  fs.writeFileSync(file, `{"${item.key}":"ambiguous",${source.slice(1)}`);
  const result = fixture.run('--preflight');
  assert.equal(result.status, 1);
  assert.equal(result.result.category, item.category);
});
test('tampered installed parser never executes', t => {
  const fixture = makeRepository(t, true);
  const marker = path.join(fixture.temporary, 'parser-executed');
  fs.appendFileSync(path.join(fixture.destination, 'node_modules/yaml/dist/index.js'), '\nrequire("node:fs").writeFileSync(' + JSON.stringify(marker) + ', "bad");\n');
  const result = fixture.run(...args);
  assert.equal(result.status, 1);
  assert.equal(result.result.category, 'parser-tree-identity');
  assert.equal(fs.existsSync(marker), false);
});
test('accepted parser lock tuple is verified before import', t => {
  const fixture = makeRepository(t, true);
  const value = clone(lock);
  value.packages['node_modules/yaml'].integrity = 'sha512-' + 'A'.repeat(86) + '==';
  fs.writeFileSync(path.join(fixture.destination, 'package-lock.json'), JSON.stringify(value));
  assert.equal(fixture.run(...args).result.category, 'parser-lock-identity');
});
test('parser tree refuses link aliases and bounded traversal overflow', t => {
  const fixture = makeRepository(t);
  const parserDirectory = path.join(fixture.temporary, 'parser');
  fs.mkdirSync(parserDirectory);
  fs.writeFileSync(path.join(parserDirectory, 'one'), 'x');
  const digest = foldParserTree(parserDirectory);
  assertReviewedParserTree(parserDirectory, digest);
  fs.linkSync(path.join(parserDirectory, 'one'), path.join(parserDirectory, 'two'));
  assert.throws(() => foldParserTree(parserDirectory), error => error.category === 'parser-tree-file');
  assert.throws(() => foldParserTree('unused', {
    stat: () => ({ isSymbolicLink: () => false, isDirectory: () => true }),
    *names() { for (let i = 0; i < 513; i++) yield 'entry' + i; },
  }), error => error.category === 'parser-tree-limit');
});
test('candidate revision cannot replace accepted contract or execute candidate validator', t => {
  const fixture = makeRepository(t, true);
  const git = (...parameters) => execFileSync('git', parameters, { cwd: fixture.temporary, encoding: 'utf8', timeout: 10000, windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'] }).trim();
  git('init');
  git('config', 'user.name', 'Fixture'); git('config', 'user.email', 'fixture@example.invalid');
  git('config', 'core.hooksPath', path.join(fixture.temporary, 'no-hooks'));
  git('add', 'package.json', 'package-lock.json', '.github/workflows/package.json', '.github/workflows/package-lock.json', '.github/workflows/build.yml', '.github/workflows/markdownlint.yml', '.github/workflows/ci-toolchain-downloads.yml');
  git('commit', '-m', 'Fixture');
  const marker = path.join(fixture.temporary, 'candidate-executed');
  const acceptedModule = fs.readFileSync(path.join(fixture.destination, 'Validate-WorkflowPolicy.mjs'));
  const acceptedContract = fs.readFileSync(path.join(fixture.destination, 'workflow-policy-contract.json'));
  fs.writeFileSync(path.join(fixture.destination, 'Validate-WorkflowPolicy.mjs'), 'throw new Error(' + JSON.stringify(marker) + ');');
  fs.writeFileSync(path.join(fixture.destination, 'workflow-policy-contract.json'), '{}');
  git('add', '.github/workflows/Validate-WorkflowPolicy.mjs', '.github/workflows/workflow-policy-contract.json');
  git('commit', '-m', 'Candidate policy is inert');
  const head = git('rev-parse', 'HEAD');
  fs.writeFileSync(path.join(fixture.destination, 'Validate-WorkflowPolicy.mjs'), acceptedModule);
  fs.writeFileSync(path.join(fixture.destination, 'workflow-policy-contract.json'), acceptedContract);
  const candidateResult = fixture.run(...args, '--input-revision', head);
  assert.equal(candidateResult.result.success, true, JSON.stringify(candidateResult));
  const dangerous = clone(fixtures['build.yml']); dangerous.permissions = { contents: 'write' };
  fs.writeFileSync(path.join(fixture.destination, 'build.yml'), JSON.stringify(dangerous));
  git('add', '.github/workflows/build.yml'); git('commit', '-m', 'Dangerous workflow');
  assert.equal(fixture.run(...args, '--input-revision', git('rev-parse', 'HEAD')).result.category, 'workflow-permissions');
});
test('obsolete catalog execution mode is rejected instead of silently claiming coverage', async () => {
  await assert.rejects(main(['--ordinary-case-catalog-data']), error => error.category === 'arguments');
});

test('immutable event acquisition survives a moved ref and refuses an unavailable object', t => {
  const temporary = fs.mkdtempSync(path.join(os.tmpdir(), 'styleguide-event-acquisition-'));
  t.after(() => {
    assert.equal(path.dirname(path.resolve(temporary)), path.resolve(os.tmpdir()));
    assert.ok(path.basename(temporary).startsWith('styleguide-event-acquisition-'));
    fs.rmSync(temporary, { recursive: true, force: true });
  });
  const git = (cwd, parameters, expectedStatus = 0) => {
    const result = spawnSync('git', [
      // Exercise the complete fixture without permitting implicit bare discovery.
      '-c', 'safe.bareRepository=explicit',
      '-c', `core.hooksPath=${path.join(temporary, 'no-hooks')}`,
      '-c', 'commit.gpgsign=false', '-c', 'core.autocrlf=false',
      '-c', 'user.name=Fixture', '-c', 'user.email=fixture@example.invalid',
      ...parameters,
    ], { cwd, encoding: 'utf8', timeout: 15000, maxBuffer: 1024 * 1024, windowsHide: true });
    assert.equal(result.error, undefined, `Git process failed: ${parameters.join(' ')}`);
    assert.equal(result.signal, null);
    assert.equal(result.status, expectedStatus, `${parameters.join(' ')}\n${result.stderr}`);
    return result.stdout;
  };
  const origin = path.join(temporary, 'bare origin');
  const writer = path.join(temporary, 'event writer');
  git(temporary, ['init', '--bare', '--object-format=sha1', '--initial-branch=event', origin]);
  git(temporary, ['init', '--object-format=sha1', '--initial-branch=event', writer]);
  // A file URL uses upload-pack and honors depth on both Windows and Linux.
  const originUrl = pathToFileURL(origin).href;
  git(writer, ['remote', 'add', 'origin', originUrl]);
  fs.writeFileSync(path.join(writer, 'event.txt'), 'event A\n');
  git(writer, ['add', 'event.txt']);
  git(writer, ['commit', '-m', 'Event A']);
  const expectedRevision = git(writer, ['rev-parse', '--verify', 'HEAD^{commit}']).trim();
  assert.match(expectedRevision, /^[0-9a-f]{40}$/);
  git(writer, ['push', 'origin', 'HEAD:refs/heads/event']);
  assert.equal(git(temporary, [`--git-dir=${origin}`, 'rev-parse', '--verify', 'refs/heads/event^{commit}']).trim(), expectedRevision);

  fs.writeFileSync(path.join(writer, 'event.txt'), 'event B\n');
  git(writer, ['add', 'event.txt']);
  git(writer, ['commit', '-m', 'Event B']);
  const movedRevision = git(writer, ['rev-parse', '--verify', 'HEAD^{commit}']).trim();
  assert.notEqual(movedRevision, expectedRevision);
  git(writer, ['push', 'origin', 'HEAD:refs/heads/event']);
  assert.equal(git(temporary, [`--git-dir=${origin}`, 'rev-parse', '--verify', 'refs/heads/event^{commit}']).trim(), movedRevision);

  const target = 'refs/remotes/event/target';
  const freshDestination = name => {
    const destination = path.join(temporary, name);
    git(temporary, ['init', '--object-format=sha1', destination]);
    git(destination, ['remote', 'add', 'origin', originUrl]);
    assert.equal(git(destination, ['for-each-ref', '--format=%(refname)']), '');
    return destination;
  };
  const fetchOptions = ['fetch', '--no-tags', '--no-recurse-submodules', '--depth=1', '--refmap=', 'origin'];
  const immutable = freshDestination('immutable destination');
  git(immutable, [...fetchOptions, `${expectedRevision}:${target}`]);
  const immutableRevision = git(immutable, ['rev-parse', '--verify', `${target}^{commit}`]).trim();
  assert.equal(immutableRevision, expectedRevision);
  assert.equal(git(immutable, ['show', `${target}:event.txt`]), 'event A\n');
  assert.equal(git(immutable, ['rev-list', '--count', target]).trim(), '1');

  const mutable = freshDestination('mutable destination');
  git(mutable, [...fetchOptions, `refs/heads/event:${target}`]);
  const mutableRevision = git(mutable, ['rev-parse', '--verify', `${target}^{commit}`]).trim();
  assert.equal(mutableRevision, movedRevision);
  assert.throws(() => assert.equal(mutableRevision, expectedRevision), { code: 'ERR_ASSERTION' });
  assert.equal(git(mutable, ['show', `${target}:event.txt`]), 'event B\n');
  assert.equal(git(mutable, ['rev-list', '--count', target]).trim(), '1');

  const missing = freshDestination('missing object destination');
  git(missing, [...fetchOptions, `${'0'.repeat(40)}:${target}`], 128);
  git(missing, ['show-ref', '--verify', '--quiet', target], 1);
  assert.equal(git(missing, ['for-each-ref', '--format=%(refname)']), '');
});
