'use strict';

const HerramientasModule = {

  async init() {
    this._bindEvents();
    await this.load();
  },

  async load() { 
    document.getElementById('bodyHerramientas').innerHTML =
      `<tr><td colspan="8" class="text-center py-5"><div class="spinner-custom"></div></td></tr>`;

    try {
      const { data } = await http('/api/herramientas');
      AppState.herramientas = data;
      this._render(data);
      updateBadges();
    } catch (e) {
      showToast('Error al cargar herramientas: ' + e.message, 'error');
    }
  },

  _render(lista) {
    setText('totalHerramientasLabel', `${lista.length} herramienta(s) registrada(s)`);
    const tbody = document.getElementById('bodyHerramientas');

    if (!lista.length) {
      tbody.innerHTML = `<tr><td colspan="8"><div class="empty-state">
        <i class="bi bi-bookmark-x"></i><p>No hay herramientas registradas</p>
      </div></td></tr>`;
      return;
    }

    tbody.innerHTML = lista.map((h, i) => {
      
      return `
        <tr>
          <td><span style="font-family:'DM Mono',monospace;font-size:12px;color:var(--text-muted)">${String(i+1).padStart(2,'0')}</span></td>
          <td>${h.categoria}</td>
          <td>${h.marca}</td>
          <td>${h.tipo}</td>
          <td>${h.modelo}</td>
          <td>${h.descripcion}</td>
          <td>${h.voltaje}</td>
          <td>
            <button class="btn-action btn-action-edit"   onclick="HerramientasModule.openEdit(${h.idherramienta})"   title="Editar"><i class="bi bi-pencil-fill"></i></button>
            <button class="btn-action btn-action-delete" onclick="HerramientasModule.confirmDel(${h.idherramienta},'${escapeHtml(h.categoria)} ${escapeHtml(h.marca)} ${escapeHtml(h.modelo)}')" title="Eliminar"><i class="bi bi-trash3-fill"></i></button>
          </td>
        </tr>`;
    }).join('');
  },

  _filter() {  },

  /* ── Modal ───────────────────────────── */
  _openModal(mode, herramienta = null) {
    const isEdit = mode === 'edit';
    setText('modalHerramientaTitle', isEdit ? 'Editar Herramienta' : 'Nueva Herramienta');

    document.getElementById('herramientaId').value = isEdit ? herramienta.idherramienta : '';
    document.getElementById('hCategoria').value = isEdit ? herramienta.idcategoria : '';
    document.getElementById('hMarca').value = isEdit ? herramienta.idmarca : '';
    document.getElementById('hTipo').value = isEdit ? herramienta.tipo : '';
    document.getElementById('hModelo').value = isEdit ? herramienta.modelo : '';
    document.getElementById('hDescripcion').value = isEdit ? herramienta.descripcion : '';
    document.getElementById('hInalambrico').value = isEdit ? herramienta.inalambrico : '';
    document.getElementById('hVoltaje').value = isEdit ? herramienta.voltaje : '';

    clearErrors(['hCategoria','hMarca','hTipo','hModelo','hDescripcion','hInalambrico','hVoltaje']);
    openOverlay('modalHerramientaOverlay');
  },

  openEdit(id) {  },

  confirmDel(id, name) { },

  async _save() { },

  _bindEvents() { 
    document.getElementById('btnNuevaHerramienta')?.addEventListener('click',    () => this._openModal('new'));
    document.getElementById('btnSaveHerramienta')?.addEventListener('click',     () => this._save());
    document.getElementById('btnCancelHerramienta')?.addEventListener('click',   () => closeOverlay('modalHerramientaOverlay'));
    document.getElementById('btnCloseModalHerramienta')?.addEventListener('click', () => closeOverlay('modalHerramientaOverlay'));
    document.getElementById('btnRefreshHerramientas')?.addEventListener('click', () => this.load());
    document.getElementById('searchHerramienta')?.addEventListener('input',      () => this._filter());
    document.getElementById('modalHerramientaOverlay')?.addEventListener('click', e => {
      if (e.target.id === 'modalHerramientaOverlay') closeOverlay('modalHerramientaOverlay');
    });
  }
};