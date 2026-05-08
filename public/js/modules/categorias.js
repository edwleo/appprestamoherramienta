"use strict";

const CategoriasModule = {
  async init() {
    this._bindEvents();
    await this.load();
  },

  async load() {
    document.getElementById("bodyCategorias").innerHTML =
      `<tr><td colspan="5" class="text-center py-5"><div class="spinner-custom"></div></td></tr>`;

    try {
      const { data } = await http("/api/categorias");
      AppState.categorias = data;
      this._render(data);
      updateBadges();
    } catch (e) {
      showToast("Error al cargar categorias: " + e.message, "error");
    }
  },

  _render(lista) {
    setText("totalCategoriasLabel", `${lista.length} categoria(s) registrada(s)`);
    const tbody = document.getElementById("bodyCategorias");

    if (!lista.length) {
      tbody.innerHTML = `<tr><td colspan="5"><div class="empty-state">
        <i class="bi bi-bookmark-x"></i><p>No hay categorías registradas</p>
      </div></td></tr>`;
      return;
    }

    tbody.innerHTML = lista
      .map((c, i) => {
        const total = AppState.productos.filter(
          (p) => p.icategoria == m.id,
        ).length;
        return `
        <tr>
          <td><span style="font-family:'DM Mono',monospace;font-size:12px;color:var(--text-muted)">${String(i + 1).padStart(2, "0")}</span></td>
          <td>
            <div class="d-flex align-items-center gap-2">
              <div style="width:32px;height:32px;background:var(--primary-light);border-radius:8px;display:flex;align-items:center;justify-content:center;color:var(--primary)">
                <i class="bi bi-bookmark-star-fill"></i>
              </div>
              <span class="fw-600">${escapeHtml(c.categoria)}</span>
            </div>
          </td>
          <td><span class="cell-precio">${c.stockminimo}</span></td>
          <td><span class="badge-garantia">${total} herramienta${total !== 1 ? "s" : ""}</span></td>
          <td>
            <button class="btn-action btn-action-edit"   onclick="CategoriasModule.openEdit(${c.idcategoria})"   title="Editar"><i class="bi bi-pencil-fill"></i></button>
            <button class="btn-action btn-action-delete" onclick="CategoriasModule.confirmDel(${c.idcategoria},'${escapeHtml(c.categoria)}')" title="Eliminar"><i class="bi bi-trash3-fill"></i></button>
          </td>
        </tr>`;
      })
      .join("");
  },

  _filter() {
    const search = document.getElementById('searchCategoria')?.value.toLowerCase() || '';
    this._render(AppState.categorias.filter(c =>
      c.categoria.toLowerCase().includes(search)
    ));
  },

  /* ── Modal ───────────────────────────── */
  _openModal(mode, categoria = null) {
    const isEdit = mode === 'edit';
    setText('modalCategoriaTitle', isEdit ? 'Editar Categoría' : 'Nueva Categoría');
    document.getElementById('categoriaId').value = isEdit ? categoria.idcategoria : '';
    document.getElementById('mCategoria').value = isEdit ? categoria.categoria : '';
    clearErrors(['mCategoria']);
    openOverlay('modalCategoriaOverlay');
  },

  openEdit(id) {
    const categoria = AppState.categorias.find(m => m.idcategoria === id);
    if (!categoria) return showToast('Categoría no encontrada', 'error');
    this._openModal('edit', categoria);
  },

  confirmDel(id, name) {
    DeleteModal.open('categoria', id, name, async () => {
      try {
        await http(`/api/categorias/${id}`, 'DELETE');
        showToast(`"${name}" eliminada correctamente`, 'success');
        await this.load();
      } catch (e) {
        showToast(e.message, 'error');
      }
    });
  },

  async _save() {
    const id     = document.getElementById('categoriaId').value;
    const nombre = document.getElementById('mCategoria').value.trim();
    const stockminimo = parseInt(document.getElementById('mStockMinimo').value);
    clearErrors(['mCategoria']);
    clearErrors(['mStockMinimo']);

    if (!nombre) {
      setError('mCategoria','err-mCategoria','El nombre de la categoria es requerido');
      return;
    }

    if (isNaN(stockminimo) || stockminimo < 0) {
      setError('mStockMinimo','err-mStockMinimo','El stock mínimo debe ser un número entero no negativo');
      return;
    }

    const isEdit = !!id;
    setLoading('btnSaveCategoria','btnSaveCategoriaText','btnSaveCategoriaSpinner', true);
    try {
      await http(isEdit ? `/api/categorias/${id}` : '/api/categorias', isEdit ? 'PUT' : 'POST', { nombrecategoria: nombre, stockminimo: stockminimo });
      showToast(`Categoría ${isEdit ? 'actualizada' : 'creada'} correctamente`, 'success');
      closeOverlay('modalCategoriaOverlay');
      await this.load();
    } catch (e) {
      showToast(e.message, 'error');
    } finally {
      setLoading('btnSaveCategoria','btnSaveCategoriaText','btnSaveCategoriaSpinner', false);
    }
  },

  _bindEvents() {
    document.getElementById('btnNuevaCategoria')?.addEventListener('click',    () => this._openModal('new'));
    document.getElementById('btnSaveCategoria')?.addEventListener('click',     () => this._save());
    document.getElementById('btnCancelCategoria')?.addEventListener('click',   () => closeOverlay('modalCategoriaOverlay'));
    document.getElementById('btnCloseModalCategoria')?.addEventListener('click', () => closeOverlay('modalCategoriaOverlay'));
    document.getElementById('btnRefreshCategorias')?.addEventListener('click', () => this.load());
    document.getElementById('searchCategoria')?.addEventListener('input',      () => this._filter());
    document.getElementById('modalCategoriaOverlay')?.addEventListener('click', e => {
      if (e.target.id === 'modalCategoriaOverlay') closeOverlay('modalCategoriaOverlay');
    });
  },
};
