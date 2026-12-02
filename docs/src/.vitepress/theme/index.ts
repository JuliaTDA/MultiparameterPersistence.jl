import type { Theme } from 'vitepress'
import { enhanceAppWithTabs } from 'vitepress-plugin-tabs/client'
import VersionPicker from '../../components/VersionPicker.vue'
import SimplicialCuts from '../components/SimplicialCuts.vue'
import Shell from './shell'
import 'virtual:mathjax-styles.css'
import './docstrings.css'

export default {
  extends: Shell,
  enhanceApp({ app }) {
    enhanceAppWithTabs(app)
    app.component('VersionPicker', VersionPicker)
    app.component('SimplicialCuts', SimplicialCuts)
  },
} satisfies Theme
