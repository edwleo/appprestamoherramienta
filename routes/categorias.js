const express = require("express");
const router = express.Router();
const db = require("../config/db");

router.get("/", async (req, res) => {
  try {
    const query = `SELECT idcategoria, categoria, stockminimo FROM categorias ORDER BY categoria ASC`;
    const [rows] = await db.query(query);
    res.json({ success: true, data: rows });
  } catch (err) {
    res
      .status(500)
      .json({
        success: false,
        message: "Error al obtener categorías",
        error: err.message,
      });
  }
});


// GET - Obtener una categoría por ID
router.get("/:id", async (req, res) => {
  try {
    const [rows] = await db.query("SELECT * FROM categorias WHERE idcategoria = ?", [
      req.params.id,
    ]);
    if (rows.length === 0) {
      return res
        .status(404)
        .json({ success: false, message: "Categoría no encontrada" });
    }
    res.json({ success: true, data: rows[0] });
  } catch (err) {
    res
      .status(500)
      .json({
        success: false,
        message: "Error al obtener la categoría",
        error: err.message,
      });
  }
});


// POST - Crear nueva categoria
router.post("/", async (req, res) => {
  const { nombrecategoria, stockminimo } = req.body;
  
  if (!nombrecategoria || nombrecategoria.trim() === "") {
    return res
      .status(400)
      .json({ success: false, message: "El nombre de la categoría es requerido" });
  }

  if (stockminimo == 0 || stockminimo === "" || stockminimo === null || isNaN(stockminimo) || parseInt(stockminimo) < 0) {
    return res
      .status(400)
      .json({ success: false, message: "El stock mínimo es requerido" });
  }

  try {
    const [result] = await db.query(
      "INSERT INTO categorias (categoria, stockminimo) VALUES (?, ?)",
      [nombrecategoria.trim(), stockminimo],
    );
    res
      .status(201)
      .json({
        success: true,
        message: "Categoría creada exitosamente",
        id: result.insertId,
      });
  } catch (err) {
    res
      .status(500)
      .json({
        success: false,
        message: "Error al crear la categoría",
        error: err.message,
      });
  }
});

// PUT - Actualizar categoría
router.put("/:id", async (req, res) => {
  const { nombrecategoria, stockminimo } = req.body;
  
  if (!nombrecategoria || nombrecategoria.trim() === "") {
    return res
      .status(400)
      .json({ success: false, message: "El nombre de la categoría es requerido" });
  }

  if (stockminimo == 0 || stockminimo === "" || stockminimo === null || isNaN(stockminimo) || parseInt(stockminimo) < 0) {
    return res
      .status(400)
      .json({ success: false, message: "El stock mínimo es requerido" });
  }

  try {
    const [result] = await db.query(
      "UPDATE categorias SET categoria = ?, stockminimo = ? WHERE idcategoria = ?",
      [nombrecategoria.trim(), stockminimo, req.params.id],
    );

    if (result.affectedRows === 0) {
      return res
        .status(404)
        .json({ success: false, message: "Categoría no encontrada" });
    }
    res.json({ success: true, message: "Categoría actualizada exitosamente" });
  } catch (err) {
    res
      .status(500)
      .json({
        success: false,
        message: "Error al actualizar la categoría",
        error: err.message,
      });
  }
});

// DELETE - Eliminar categoria
router.delete("/:id", async (req, res) => {
  try {
    // Verificar si tiene productos asociados
    const [herramientas] = await db.query(
      "SELECT COUNT(*) as total FROM herramientas WHERE idcategoria = ?",
      [req.params.id],
    );
    if (herramientas[0].total > 0) {
      return res
        .status(409)
        .json({
          success: false,
          message: `No se puede eliminar: la categoría tiene ${herramientas[0].total} herramienta(s) asociado(s)`,
        });
    }
    const [result] = await db.query("DELETE FROM categorias WHERE idcategoria = ?", [
      req.params.id,
    ]);
    if (result.affectedRows === 0) {
      return res
        .status(404)
        .json({ success: false, message: "Categoría no encontrada" });
    }
    res.json({ success: true, message: "Categoría eliminada exitosamente" });
  } catch (err) {
    res
      .status(500)
      .json({
        success: false,
        message: "Error al eliminar la categoría",
        error: err.message,
      });
  }
});


module.exports = router;