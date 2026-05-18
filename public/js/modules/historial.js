"use strict";

const HistorialModule = {
  async init() {
    this._bindEvents();
    await this.load();
  },

  async load() {},

  _render(lista) {},

  _filter() {},

  /* ── Modal ───────────────────────────── */
  _openModal(mode, template = null) {},

  openEdit(id) {},

  confirmDel(id, name) {},

  async _save() {},

  _bindEvents() {
    const btnBuscar = document.getElementById("btnBuscar");
    const btnReiniciar = document.getElementById("btnReiniciar");
    const btnExportarPdf = document.getElementById("btnExportarPdf");
    const filtroCategoria = document.getElementById("filtroCategoria");
    const tablaFilas = document.querySelectorAll("#tbodyHistorial tr");
    const contadorRegistros = document.getElementById("contadorRegistros");

    btnBuscar.addEventListener("click", function () {
      const catSeleccionada = filtroCategoria.value;
      let filasVisibles = 0;

      tablaFilas.forEach((fila) => {
        const catFila = fila.getAttribute("data-categoria");

        // Condición lógica de filtrado
        if (catSeleccionada === "TODAS" || catFila === catSeleccionada) {
          fila.style.display = ""; // Muestra la fila
          filasVisibles++;
        } else {
          fila.style.display = "none"; // Oculta la fila
        }
      });

      // Actualizar contador visual
      contadorRegistros.textContent = `Mostrando: ${filasVisibles} fila(s)`;

      // Efecto visual rápido de búsqueda completada
      btnBuscar.innerHTML = '<i class="bi bi-check-lg me-1"></i>¡Filtrado!';
      btnBuscar.classList.replace("btn-primary", "btn-success");
      setTimeout(() => {
        btnBuscar.innerHTML =
          '<i class="bi bi-search me-1"></i>Buscar Historial';
        btnBuscar.classList.replace("btn-success", "btn-primary");
      }, 1000);
    });
    // --- FUNCIÓN REINICIAR ---
    btnReiniciar.addEventListener("click", function () {
      // Restablecer valores del formulario
      document.getElementById("fechaInicio").value = "2026-05-01";
      document.getElementById("fechaFin").value = "2026-05-17";
      filtroCategoria.value = "TODAS";

      // Volver a mostrar todas las filas de la tabla
      tablaFilas.forEach((fila) => (fila.style.display = ""));
      contadorRegistros.textContent = `Mostrando: ${tablaFilas.length} filas`;
    });

    // --- FUNCIÓN EMITIR PDF (SIMULADO) ---
    btnExportarPdf.addEventListener("click", function () {
      alert(
        "Simulación: Generando archivo PDF con los registros filtrados actualmente en pantalla...",
      );
    });
  },
};
