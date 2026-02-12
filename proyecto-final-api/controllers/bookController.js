const db = require('../config/database');
const path = require('path');
const fs = require('fs').promises;

// Obtener todos los libros
exports.getAll = async (req, res) => {
    try {
        const { search } = req.query;

        let query = 'SELECT * FROM books';
        let params = [];

        if (search) {
            query += ' WHERE title LIKE ? OR author LIKE ? OR genre LIKE ? OR isbn LIKE ?';
            const searchPattern = `%${search}%`;
            params = [searchPattern, searchPattern, searchPattern, searchPattern];
        }

        query += ' ORDER BY created_at DESC';

        const [books] = await db.query(query, params);

        res.json({
            success: true,
            data: books
        });
    } catch (error) {
        console.error('Error al obtener libros:', error);
        res.status(500).json({
            success: false,
            message: 'Error al obtener libros'
        });
    }
};

// Obtener un libro por ID
exports.getById = async (req, res) => {
    try {
        const { id } = req.params;

        const [books] = await db.query('SELECT * FROM books WHERE id = ?', [id]);

        if (books.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Libro no encontrado'
            });
        }

        res.json({
            success: true,
            data: books[0]
        });
    } catch (error) {
        console.error('Error al obtener libro:', error);
        res.status(500).json({
            success: false,
            message: 'Error al obtener libro'
        });
    }
};

// Crear libro
exports.create = async (req, res) => {
    try {
        const { title, author, isbn, year, genre, publisher, pages, language, description, available } = req.body;
        const image_url = req.file ? `/uploads/${req.file.filename}` : null;

        // Validaciones
        if (!title || !author) {
            return res.status(400).json({
                success: false,
                message: 'Título y autor son requeridos'
            });
        }

        // CONVERTIR available a 0 o 1
        const availableValue = available === 'false' || available === false || available === '0' ? 0 : 1;

        const query = `INSERT INTO books (title, author, isbn, year, genre, publisher, pages, language, description, image_url, available)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`;

        const [result] = await db.query(query, [
            title,
            author,
            isbn || null,
            year || null,
            genre || null,
            publisher || null,
            pages || null,
            language || 'Español',
            description || null,
            image_url,
            availableValue
        ]);

        res.status(201).json({
            success: true,
            message: 'Libro creado exitosamente',
            data: {
                id: result.insertId,
                title,
                author,
                image_url
            }
        });
    } catch (error) {
        console.error('Error al crear libro:', error);
        res.status(500).json({
            success: false,
            message: 'Error al crear libro'
        });
    }
};

// Actualizar libro
exports.update = async (req, res) => {
    try {
        const { id } = req.params;
        const { title, author, isbn, year, genre, publisher, pages, language, description, available } = req.body;

        // Verificar si el libro existe
        const [existing] = await db.query('SELECT * FROM books WHERE id = ?', [id]);
        if (existing.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Libro no encontrado'
            });
        }

        // Validaciones
        if (!title || !author) {
            return res.status(400).json({
                success: false,
                message: 'Título y autor son requeridos'
            });
        }

        let image_url = existing[0].image_url;

        // Si hay nueva imagen
        if (req.file) {
            // Eliminar imagen anterior si existe
            if (existing[0].image_url) {
                const oldImagePath = path.join(__dirname, '..', existing[0].image_url);
                try {
                    await fs.unlink(oldImagePath);
                } catch (err) {
                    console.log('Error al eliminar imagen anterior:', err.message);
                }
            }
            image_url = `/uploads/${req.file.filename}`;
        }

        // CONVERTIR available a 0 o 1
        const availableValue = available === 'false' || available === false || available === '0' ? 0 : 1;

        const query = `UPDATE books SET 
      title = ?, 
      author = ?, 
      isbn = ?, 
      year = ?, 
      genre = ?, 
      publisher = ?,
      pages = ?,
      language = ?,
      description = ?, 
      image_url = ?,
      available = ? 
      WHERE id = ?`;

        await db.query(query, [
            title,
            author,
            isbn || null,
            year || null,
            genre || null,
            publisher || null,
            pages || null,
            language || 'Español',
            description || null,
            image_url,
            availableValue,
            id
        ]);

        res.json({
            success: true,
            message: 'Libro actualizado exitosamente',
            data: {
                id,
                title,
                author,
                image_url
            }
        });
    } catch (error) {
        console.error('Error al actualizar libro:', error);
        res.status(500).json({
            success: false,
            message: 'Error al actualizar libro'
        });
    }
};

// Eliminar libro
exports.delete = async (req, res) => {
    try {
        const { id } = req.params;

        // Verificar si el libro existe
        const [existing] = await db.query('SELECT * FROM books WHERE id = ?', [id]);
        if (existing.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Libro no encontrado'
            });
        }

        // Eliminar imagen si existe
        if (existing[0].image_url) {
            const imagePath = path.join(__dirname, '..', existing[0].image_url);
            try {
                await fs.unlink(imagePath);
            } catch (err) {
                console.log('Error al eliminar imagen:', err.message);
            }
        }

        await db.query('DELETE FROM books WHERE id = ?', [id]);

        res.json({
            success: true,
            message: 'Libro eliminado exitosamente'
        });
    } catch (error) {
        console.error('Error al eliminar libro:', error);
        res.status(500).json({
            success: false,
            message: 'Error al eliminar libro'
        });
    }
};
