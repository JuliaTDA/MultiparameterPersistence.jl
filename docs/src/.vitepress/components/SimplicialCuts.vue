<script setup lang="ts">
import { computed, onMounted, ref, shallowRef } from 'vue'

interface Cut {
  layers: number[][][]
  h0: number
  h1: number
}

const props = defineProps<{ source: string }>()
const data = shallowRef<Cut[][]>()
const scaleIndex = ref(1)
const levelIndex = ref(0)
const edgesVisible = ref(true)
const facesVisible = ref(true)
const scaleLabels = ['0', '1', '√2', '6']
const levelLabels = ['0', '2']
const positions = [[128, 222], [300, 222], [300, 50], [128, 50], [431, 34]]
const labelOffsets = [[-20, 28], [11, 28], [11, 10], [-20, -12], [13, -9]]
const cut = computed(() => data.value?.[scaleIndex.value]?.[levelIndex.value])
const plotPoints = (simplex: number[]) => simplex.map(v => positions[v - 1].join(',')).join(' ')
const plural = (count: number, singular: string, other: string) =>
  `${count} ${count === 1 ? singular : other}`
onMounted(() => {
  const serialized = document.getElementById(props.source)?.dataset.cuts
  if (serialized) data.value = JSON.parse(serialized)
})
</script>

<template>
  <figure v-if="cut" class="cut-explorer">
    <div class="cut-controls">
      <label>
        Rips scale
        <select v-model.number="scaleIndex">
          <option v-for="(scale, i) in scaleLabels" :key="scale" :value="i">{{ scale }}</option>
        </select>
      </label>
      <label>
        Function level
        <select v-model.number="levelIndex">
          <option v-for="(level, i) in levelLabels" :key="level" :value="i">{{ level }}</option>
        </select>
      </label>
      <fieldset>
        <legend>Visible layers</legend>
        <label><input v-model="edgesVisible" type="checkbox"> Edges</label>
        <label><input v-model="facesVisible" type="checkbox"> Faces</label>
      </fieldset>
    </div>
    <svg class="cut-diagram" viewBox="0 0 520 270" role="img"
         :aria-label="`Simplicial complex at scale ${scaleLabels[scaleIndex]} and level ${levelLabels[levelIndex]}`">
      <g v-if="facesVisible" class="cut-faces">
        <polygon v-for="face in cut.layers[2]" :key="face.join(',')" :points="plotPoints(face)" />
      </g>
      <g v-if="edgesVisible" class="cut-edges" :class="{ 'cut-loop': cut.h1 === 1 }">
        <polyline v-for="edge in cut.layers[1]" :key="edge.join(',')" :points="plotPoints(edge)" />
      </g>
      <g class="cut-vertices">
        <g v-for="([x, y], i) in positions" :key="i">
          <circle :cx="x" :cy="y" r="7" :class="{ 'cut-absent': !cut.layers[0].some(v => v[0] === i + 1) }" />
          <text :x="x + labelOffsets[i][0]" :y="y + labelOffsets[i][1]">{{ i + 1 }}</text>
        </g>
      </g>
    </svg>
    <figcaption>
      <span class="cut-counts" aria-live="polite">
        {{ plural(cut.layers[0].length, 'vertex', 'vertices') }} ·
        {{ plural(cut.layers[1].length, 'edge', 'edges') }} ·
        {{ plural(cut.layers[2].length, 'face', 'faces') }} ·
        H₀ = {{ cut.h0 }} · H₁ = {{ cut.h1 }}
      </span>
      <span class="cut-key">An open circle marks an excluded vertex.</span>
    </figcaption>
  </figure>
</template>

<style scoped>
.cut-explorer {
  --complex-ink: var(--vp-c-text-1);
  --complex-face: #8068bc;
  --complex-loop: #a0511b;
  margin: 1.5rem 0;
  padding: 1rem clamp(.75rem, 3vw, 1.5rem);
  background: var(--vp-c-bg-soft);
  border: 1px solid var(--vp-c-divider);
  border-radius: .6rem;
}
:global(.dark) .cut-explorer {
  --complex-face: #b89af7;
  --complex-loop: #eda361;
}
.cut-controls {
  display: flex;
  flex-wrap: wrap;
  align-items: end;
  gap: .6rem 1.15rem;
}
.cut-controls label, .cut-controls legend { font-size: .875rem; }
.cut-controls select {
  display: block;
  appearance: auto;
  min-width: 5rem;
  margin-top: .25rem;
  padding: .3rem .45rem;
  color: var(--complex-ink);
  background: var(--vp-c-bg);
  border: 1px solid var(--vp-c-divider);
  border-radius: .25rem;
}
.cut-controls fieldset {
  display: flex;
  flex-wrap: wrap;
  gap: 0 .75rem;
  padding: 0;
  margin: 0 0 .12rem;
  border: 0;
}
.cut-controls input {
  appearance: auto;
  accent-color: var(--vp-c-brand-1);
  vertical-align: -.05em;
}
.cut-controls :is(select, input):focus-visible {
  outline: 2px solid var(--vp-c-brand-1);
  outline-offset: 3px;
}
.cut-diagram {
  display: block;
  width: 100%;
  max-width: 35rem;
  margin: .6rem auto .25rem;
  color: var(--complex-ink);
}
.cut-faces { fill: var(--complex-face); fill-opacity: .17; }
.cut-edges { fill: none; stroke: var(--complex-ink); stroke-width: 2; stroke-linecap: round; }
.cut-edges.cut-loop { stroke: var(--complex-loop); stroke-width: 3.5; }
.cut-vertices circle { fill: currentColor; stroke: var(--vp-c-bg-soft); stroke-width: 2; }
.cut-vertices .cut-absent { fill: var(--vp-c-bg-soft); stroke: var(--vp-c-text-2); }
.cut-vertices text { fill: currentColor; font-size: 21px; font-weight: 600; }
.cut-explorer figcaption { display: grid; gap: .18rem; }
.cut-counts { font-weight: 600; font-variant-numeric: tabular-nums; }
.cut-key { color: var(--vp-c-text-2); font-size: .875rem; }
</style>
