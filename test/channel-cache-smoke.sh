#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)

cd "$ROOT_DIR"
node - <<'EOF'
import * as core from './js-out/calcit.core.mjs'
import * as rt from './js-out/$runtime.mjs'
import assert from 'node:assert/strict'
import mermaid from 'mermaid'
import * as echarts from 'echarts'
import { cache_renderer_channel_state, restore_renderer_channel_state, updater } from './js-out/app.updater.mjs'
import { build_echarts_option, validate_layout, build_mermaid_render_payload, render_mermaid_on, echarts_instance_option, render_echarts_on_$x_, dispose_echarts_on_$x_ } from './js-out/app.comp.container.mjs'
import { store, DispatchOp } from './js-out/app.schema.mjs'

const tags = core.init_tags(['renderer', 'layout-id', 'workspace-entry', 'channel-cache'])
const read = (value, key) => core.option_$o_unwrap(core.get(value, key))
const channel = core._PCT__$o__$o_(core.Option, core.newTag('some'), 'alpha')
const parseEdn = (text) => rt.$parseCirruEdnRaw(text)

let renderer = read(store, tags.renderer)
renderer = rt.$mapAssoc(renderer, tags['layout-id'], 'layout-a')
renderer = rt.$mapAssoc(renderer, tags['workspace-entry'], parseEdn('{} (:layout-id |layout-a)'))

renderer = cache_renderer_channel_state(renderer, channel)
renderer = rt.$mapDissoc(renderer, tags['layout-id'])
renderer = rt.$mapDissoc(renderer, tags['workspace-entry'])
renderer = restore_renderer_channel_state(renderer, channel)

const restoredLayoutId = read(renderer, tags['layout-id'])
const restoredWorkspaceEntry = read(renderer, tags['workspace-entry'])
const restoredWorkspaceLayoutId = read(restoredWorkspaceEntry, tags['layout-id'])
const cachedChannels = read(renderer, tags['channel-cache']).size

if (restoredLayoutId !== 'layout-a') {
  console.error('Expected layout-id to be restored for alpha, got:', restoredLayoutId)
  process.exit(1)
}

if (restoredWorkspaceLayoutId !== 'layout-a') {
  console.error('Expected workspace-entry layout-id to be restored for alpha, got:', restoredWorkspaceLayoutId)
  process.exit(1)
}

if (cachedChannels < 1) {
  console.error('Expected at least one cached channel entry, got:', cachedChannels)
  process.exit(1)
}

console.log('channel cache smoke passed')

// Real reload regression: EDN restores enum payloads but not their nominal prototype.
// Rebuild the application model from the saved DSL, including channel/workspace restore.
const stateTags = core.init_tags(['renderer', 'layout', 'layout-dsl', 'workspace-entry', 'layout-data'])
const dsl = parseEdn(`{} (:type |column)
  :children $ []
    {} (:type |text) (:text "|031 persisted layout 🐈")
    {} (:type |chart) (:kind |pie) (:title |Revenue)
      :series $ [] ({} (:label |zero) (:value 0)) ({} (:label |loss) (:value -3))`)
const layout = validate_layout(dsl)
const entry = core._$n__$M_(stateTags['layout-dsl'], dsl, stateTags['layout-data'], layout)
let persistedRenderer = rt.$mapAssoc(read(store, stateTags.renderer), stateTags.layout, layout)
persistedRenderer = rt.$mapAssoc(persistedRenderer, stateTags['layout-dsl'], dsl)
persistedRenderer = rt.$mapAssoc(persistedRenderer, stateTags['workspace-entry'], entry)
persistedRenderer = cache_renderer_channel_state(persistedRenderer, channel)
const serialized = core.format_cirru_edn(rt.$mapAssoc(store, stateTags.renderer, persistedRenderer))
const parsed = parseEdn(serialized)
assert.notEqual(read(read(parsed, stateTags.renderer), stateTags.layout).__enum, layout.__enum)
const hydrated = updater(store, core._PCT__$o__$o_(DispatchOp, core.newTag('hydrate-storage'), parsed), 'synthetic-hydrate', 0)
const hydratedRenderer = read(hydrated, stateTags.renderer)
assert.equal(read(hydratedRenderer, stateTags.layout).__enum, layout.__enum)
const restoredChannel = restore_renderer_channel_state(hydratedRenderer, channel)
assert.equal(read(restoredChannel, stateTags.layout).__enum, layout.__enum)
const workspace = updater(hydrated, core._PCT__$o__$o_(DispatchOp, core.newTag('load-workspace-report')), 'synthetic-workspace', 0)
const restoredLayout = read(read(workspace, stateTags.renderer), stateTags.layout)
assert.equal(restoredLayout.__enum, layout.__enum)
const [text, chart] = restoredLayout.fields[0]
assert.equal(text.fields[0], '031 persisted layout 🐈')
const [kind, title, points] = chart.fields
const options = build_echarts_option(points, kind, title)
const series = read(options, core.newTag('series'))[0]
assert.equal(read(series, core.newTag('type')), 'pie')
assert.equal(read(read(options, core.newTag('title')), core.newTag('text')), 'Revenue')
assert.deepEqual(
  read(series, core.newTag('data')).map(point =>
    [read(point, core.newTag('name')), read(point, core.newTag('value'))]),
  [['zero', 0], ['loss', -3]],
)

const fallback = validate_layout(parseEdn('{} (:type |chart) (:kind |unknown) (:title |) (:series ([]))'))
const [fallbackKind, fallbackTitle, fallbackPoints] = fallback.fields
const fallbackOptions = build_echarts_option(fallbackPoints, fallbackKind, fallbackTitle)
assert.equal(read(read(fallbackOptions, core.newTag('series'))[0], core.newTag('type')), 'bar')
assert.equal(rt.$mapHas(fallbackOptions, core.newTag('title')), false)

for (const chartType of ['bar', 'line', 'scatter']) {
  const axisChart = validate_layout(parseEdn(`{} (:type |chart) (:kind |${chartType})
  :series $ [] ({} (:label |zero) (:value 0)) ({} (:label |loss) (:value -3))`))
  const [kind, title, points] = axisChart.fields
  const options = build_echarts_option(points, kind, title)
  const series = read(options, core.newTag('series'))[0]
  assert.equal(read(series, core.newTag('type')), chartType)
  assert.deepEqual(read(series, core.newTag('data')), [0, -3])
  assert.deepEqual(read(read(options, core.newTag('xAxis')), core.newTag('data')), ['zero', 'loss'])
}

console.log('persisted layout, channel and workspace nominal restoration passed')

// Mermaid permits bindFunctions to be absent; when present it must receive the output node.
const originalRender = mermaid.render
const originalInitialize = mermaid.initialize
const mermaidOutput = { innerHTML: '' }
const mermaidRoot = { querySelector: () => mermaidOutput }
let bindings = 0
try {
  mermaid.initialize = () => {}
  for (const [source, result] of [
    ['missing-binding', Object.freeze({ svg: '<svg/>' })],
    ['undefined-binding', Object.freeze({ svg: '<svg/>', bindFunctions: undefined })],
    ['present-binding', Object.freeze({ svg: '<svg/>', bindFunctions: (el) => { assert.equal(el, mermaidOutput); bindings++ } })],
  ]) {
    mermaidOutput.innerHTML = ''
    mermaid.render = async () => result
    await render_mermaid_on(mermaidRoot, build_mermaid_render_payload(source))
    assert.equal(mermaidOutput.innerHTML, '<svg/>')
  }
  assert.equal(bindings, 1)
} finally {
  mermaid.render = originalRender
  mermaid.initialize = originalInitialize
}
console.log('Mermaid optional binding passed')

// The host lookup may return null or undefined; an existing chart must be reused and disposed.
for (const missing of [null, undefined]) {
  assert.equal(echarts_instance_option(missing).tag, 'none')
}
const canvasContext = new Proxy({ measureText: (text) => ({ width: String(text).length * 8 }), canvas: null }, {
  get: (target, key) => key in target ? target[key] : () => {},
  set: (target, key, value) => { target[key] = value; return true },
})
const chartHost = { nodeName: 'CANVAS', width: 320, height: 200, clientWidth: 320, clientHeight: 200, style: {}, getContext: () => canvasContext }
canvasContext.canvas = chartHost
let testChart
try {
  render_echarts_on_$x_(chartHost, core._$n__$M_())
  testChart = echarts.getInstanceByDom(chartHost)
  assert.ok(testChart)
  render_echarts_on_$x_(chartHost, core._$n__$M_())
  assert.equal(echarts.getInstanceByDom(chartHost), testChart)
  dispose_echarts_on_$x_(chartHost)
  assert.equal(testChart.isDisposed(), true)
  assert.doesNotThrow(() => dispose_echarts_on_$x_({ getAttribute: () => null }))
} finally {
  if (testChart && !testChart.isDisposed()) testChart.dispose()
}
console.log('ECharts instance creation, reuse and disposal passed')
EOF
