const express = require('express');
const router = express.Router();
const bookController = require('../controllers/bookController');
const { authMiddleware } = require('../middleware/auth');
const upload = require('../config/multer');

// Todas las rutas requieren autenticación
router.use(authMiddleware);

// GET /api/books - Obtener todos los libros (con filtros)
router.get('/', bookController.getAll);

// GET /api/books/:id - Obtener un libro por ID
router.get('/:id', bookController.getById);

// POST /api/books - Crear nuevo libro
router.post('/', upload.single('image'), bookController.create);

// PUT /api/books/:id - Actualizar libro
router.put('/:id', upload.single('image'), bookController.update);

// DELETE /api/books/:id - Eliminar libro
router.delete('/:id', bookController.delete);

module.exports = router;
