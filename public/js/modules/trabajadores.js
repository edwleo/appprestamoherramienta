'use strict';

const TrabajadoresModule = {

  async init() {
    this._bindEvents();
    await this.load();
  },

  async load() {
    document.getElementById('bodyTrabajadores').innerHTML =
      `<tr><td colspan="7" class="text-center py-5"><div class="spinner-custom"></div></td></tr>`;

    try {
      const { data } = await http('/api/trabajadores');
      AppState.trabajadores = data;
      this._render(data);
      updateBadges();
    } catch (e) {
      showToast('Error al cargar trabajadores: ' + e.message, 'error');
    }
  },

  _render(lista) {
    setText('totalTrabajadoresLabel', `${lista.length} trabajador(es) registrado(s)`);
    const tbody = document.getElementById('bodyTrabajadores');

    if (!lista.length) {
      tbody.innerHTML = `<tr><td colspan="7"><div class="empty-state">
        <i class="bi bi-bookmark-x"></i><p>No hay trabajadores registradas</p>
      </div></td></tr>`;
      return;
    }

    tbody.innerHTML = lista.map((t, i) => {
      
      return `
        <tr>
          <td><span style="font-family:'DM Mono',monospace;font-size:12px;color:var(--text-muted)">${String(i+1).padStart(2,'0')}</span></td>
          <td>${escapeHtml(t.apellidos)}</td>
          <td>${escapeHtml(t.nombres)}</td>
          <td>${escapeHtml(t.tipodoc)}</td>
          <td>${escapeHtml(t.nrodoc)}</td>
          <td>${escapeHtml(t.telefono)}</td>
          <td>
            <button class="btn-action btn-action-edit"   onclick="TrabajadoresModule.openEdit(${t.idpersona})"   title="Editar"><i class="bi bi-pencil-fill"></i></button>
            <button class="btn-action btn-action-delete" onclick="TrabajadoresModule.confirmDel(${t.idpersona},'${escapeHtml(t.apellidos)} ${escapeHtml(t.nombres)}')" title="Eliminar"><i class="bi bi-trash3-fill"></i></button>
          </td>
        </tr>`;
    }).join('');
  },

  _filter() {  },

  /* ── Modal ───────────────────────────── */
  _openModal(mode, trabajador = null) {
    const isEdit = mode === 'edit';
    setText('modalTrabajadorTitle', isEdit ? 'Editar Trabajador' : 'Nuevo Trabajador');

    document.getElementById('trabajadorId').value = isEdit ? trabajador.idpersona : '';
    document.getElementById('tApellidos').value = isEdit ? trabajador.apellidos : '';
    document.getElementById('tNombres').value = isEdit ? trabajador.nombres : '';
    document.getElementById('tTipoDoc').value = isEdit ? trabajador.tipodoc : '';
    document.getElementById('tNroDoc').value = isEdit ? trabajador.nrodoc : '';
    document.getElementById('tTelefono').value = isEdit ? trabajador.telefono : '';
    document.getElementById('tDireccion').value = isEdit ? trabajador.direccion : '';

    clearErrors(['tApellidos', 'tNombres', 'tTipoDoc', 'tNroDoc', 'tTelefono', 'tDireccion']);
    openOverlay('modalTrabajadorOverlay');
  },

  openEdit(id) {  },

  confirmDel(id, name) { },

  async _save() { },

  _bindEvents() {
    document.getElementById('btnNuevaTrabajador')?.addEventListener('click',    () => this._openModal('new'));
    document.getElementById('btnSaveTrabajador')?.addEventListener('click',     () => this._save());
    document.getElementById('btnCancelTrabajador')?.addEventListener('click',   () => closeOverlay('modalTrabajadorOverlay'));
    document.getElementById('btnCloseModalTrabajador')?.addEventListener('click', () => closeOverlay('modalTrabajadorOverlay'));
    document.getElementById('btnRefreshTrabajadores')?.addEventListener('click', () => this.load());
    document.getElementById('searchTrabajador')?.addEventListener('input',      () => this._filter());
    document.getElementById('modalTrabajadorOverlay')?.addEventListener('click', e => {
      if (e.target.id === 'modalTrabajadorOverlay') closeOverlay('modalTrabajadorOverlay');
    });
  }
};