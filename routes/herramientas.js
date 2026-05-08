const express = require("express");
const router = express.Router();
const db = require("../config/db");

router.get("/", async (req, res) => {
  try {
    const query = `SELECT * FROM herramientas`;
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

module.exports = router;