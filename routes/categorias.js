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


module.exports = router;