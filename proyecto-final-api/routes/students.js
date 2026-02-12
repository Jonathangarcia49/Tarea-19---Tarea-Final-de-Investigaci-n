const express = require('express');
const router = express.Router();
const studentController = require('../controllers/studentController');
const { authMiddleware } = require('../middleware/auth');
const upload = require('../config/multer');

// Todas las rutas requieren autenticación
router.use(authMiddleware);

// GET /api/students - Obtener todos los estudiantes (con filtros)
router.get('/', studentController.getAll);

// GET /api/students/:id - Obtener un estudiante por ID
router.get('/:id', studentController.getById);

// POST /api/students - Crear nuevo estudiante
router.post('/', upload.single('image'), studentController.create);

// PUT /api/students/:id - Actualizar estudiante
router.put('/:id', upload.single('image'), studentController.update);

// DELETE /api/students/:id - Eliminar estudiante
router.delete('/:id', studentController.delete);

module.exports = router;
