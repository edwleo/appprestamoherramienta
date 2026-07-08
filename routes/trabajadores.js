const express = require("express");
const router = express.Router();
const db = require("../config/db");

// GET - Obtener todas las marcas
router.get("/", async (req, res) => {
  try {
    const [rows] = await db.query(
      "SELECT * FROM personas",
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    res
      .status(500)
      .json({
        success: false,
        message: "Error al obtener datos de los trabajadores",
        error: err.message,
      });
  }
});

router.get("/:id", async (req, res) => {
  try {
    const [rows] = await db.query("SELECT * FROM personas WHERE nrodoc = ?", [req.params.id] );

    if (rows.length === 0){ return res.status(404).json({ success: false, message: 'No encontrado' }) }
    res.json({ success: true, data: rows[0] });
  } catch (err) {
    res
      .status(500)
      .json({
        success: false,
        message: "Error al obtener datos de los trabajadores",
        error: err.message,
      });
  }
});

module.exports = router;