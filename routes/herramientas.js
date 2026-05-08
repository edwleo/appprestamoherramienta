const express = require("express");
const router = express.Router();
const db = require("../config/db");

router.get("/", async (req, res) => {
  try {
    const query = `
    SELECT
    h.idherramienta, h.idcategoria, h.idmarca, h.tipo, h.modelo, h.descripcion, h.fotografia, h.esinalambrico, h.voltaje,
      c.categoria, m.marca
    FROM herramientas h
      INNER JOIN categorias c ON c.idcategoria = h.idcategoria
      INNER JOIN marcas m ON m.idmarca = h.idmarca
      ORDER BY h.idherramienta DESC
    `;

    const [rows] = await db.query(query);
    res.json({ success: true, data: rows });
  } catch (err) {
    res
      .status(500)
      .json({
        success: false,
        message: "Error al obtener herramientas",
        error: err.message,
      });
  }
});

// GET - Obtener una herramienta por ID
router.get("/:id", async (req, res) => {
  try {
    const query = `
    SELECT
    h.idherramienta, h.idcategoria, h.idmarca, h.tipo, h.modelo, h.descripcion, h.fotografia, h.esinalambrico, h.voltaje,
      c.categoria, m.marca
    FROM herramientas h
      INNER JOIN categorias c ON c.idcategoria = h.idcategoria
      INNER JOIN marcas m ON m.idmarca = h.idmarca
      WHERE h.idherramienta = ?
      ORDER BY h.idherramienta DESC
    `;

    const [rows] = await db.query(query, [req.params.id]);

    if (rows.length === 0) {
      return res
        .status(404)
        .json({ success: false, message: "Herramienta no encontrada" });
    }
    res.json({ success: true, data: rows[0] });
  } catch (err) {
    res
      .status(500)
      .json({
        success: false,
        message: "Error al obtener la herramienta",
        error: err.message,
      });
  }
});


// POST - Crear nueva marca
router.post("/", async (req, res) => {
  const { idcategoria, idmarca, tipo, modelo, descripcion, esinalambrico, voltaje } = req.body;
  
  if (!idcategoria || idcategoria.trim() === "") {
    return res
      .status(400)
      .json({ success: false, message: "La categoría es requerido" });
  }

  if (idmarca === undefined || idmarca.trim() === "") {
    return res
      .status(400)
      .json({ success: false, message: "La marca es requerido" });
  }

  if (modelo === undefined || modelo.trim() === "") {
    return res
      .status(400)
      .json({ success: false, message: "El modelo es requerido" });
  }

  if (descripcion === undefined || descripcion.trim() === "") {
    return res
      .status(400)
      .json({ success: false, message: "La descripción es requerido" });
  }

  try {
    const query = `INSERT INTO herramientas (idcategoria, idmarca, tipo, modelo, descripcion, esinalambrico, voltaje) VALUES (?,?,?,?,?,?,?)`;
    const [result] = await db.query(query, [idcategoria, idmarca, tipo, modelo, descripcion, esinalambrico, voltaje] );

    res
      .status(201)
      .json({
        success: true,
        message: "Herramienta creada exitosamente",
        id: result.insertId,
      });
  } catch (err) {
    res
      .status(500)
      .json({
        success: false,
        message: "Error al crear la herramienta",
        error: err.message,
      });
  }
});

module.exports = router;