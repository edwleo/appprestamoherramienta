/**
 * modules/template.js
 * Solo conoce el DOM de views/template.html
 */

'use strict';

//NO OLVIDE ACTUALIZAR ESTE NOMBRE
const templateModule = {

  async init() {
    this._bindEvents();
    await this.load();
  },

  async load() {  },

  _render(lista) { },

  _filter() {  },

  /* ── Modal ───────────────────────────── */
  _openModal(mode, template = null) {  },

  openEdit(id) {  },

  confirmDel(id, name) { },

  async _save() { },

  _bindEvents() { }
};