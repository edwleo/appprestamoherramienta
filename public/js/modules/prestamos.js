'use strict';

const PrestamosModule = {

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

  async buscarPersona(){
    const dni = document.getElementById('dniTrabajador').value
    if (dni.length >= 8){
      try {
        const { data } = await http(`/api/trabajadores/${dni}`);
        console.log(data)
      } catch (e) {
        console.log(e)
        showToast('No encontrado', 'error');
      }
    }
  },

  _bindEvents() {
    document.getElementById('btnBuscarTrabajador').addEventListener('click', () => this.buscarPersona())
  }
};