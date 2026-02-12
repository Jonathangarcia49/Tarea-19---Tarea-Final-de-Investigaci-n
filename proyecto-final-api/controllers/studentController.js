const db = require('../config/database');
const path = require('path');
const fs = require('fs').promises;

// Obtener todos los estudiantes
exports.getAll = async (req, res) => {
    try {
        const { search } = req.query;

        let query = 'SELECT * FROM students';
        let params = [];

        if (search) {
            query += ' WHERE first_name LIKE ? OR last_name LIKE ? OR email LIKE ? OR student_code LIKE ? OR career LIKE ?';
            const searchPattern = `%${search}%`;
            params = [searchPattern, searchPattern, searchPattern, searchPattern, searchPattern];
        }

        query += ' ORDER BY created_at DESC';

        const [students] = await db.query(query, params);

        res.json({
            success: true,
            data: students
        });
    } catch (error) {
        console.error('Error al obtener estudiantes:', error);
        res.status(500).json({
            success: false,
            message: 'Error al obtener estudiantes'
        });
    }
};

// Obtener un estudiante por ID
exports.getById = async (req, res) => {
    try {
        const { id } = req.params;

        const [students] = await db.query('SELECT * FROM students WHERE id = ?', [id]);

        if (students.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Estudiante no encontrado'
            });
        }

        res.json({
            success: true,
            data: students[0]
        });
    } catch (error) {
        console.error('Error al obtener estudiante:', error);
        res.status(500).json({
            success: false,
            message: 'Error al obtener estudiante'
        });
    }
};

// Crear estudiante
exports.create = async (req, res) => {
    try {
        const { first_name, last_name, email, phone, student_code, career, semester, birth_date, address, active } = req.body;
        const image_url = req.file ? `/uploads/${req.file.filename}` : null;

        // Validaciones
        if (!first_name || !last_name || !email || !student_code) {
            return res.status(400).json({
                success: false,
                message: 'Nombre, apellido, email y código son requeridos'
            });
        }

        // CONVERTIR active a 0 o 1
        const activeValue = active === 'false' || active === false || active === '0' ? 0 : 1;

        const query = `INSERT INTO students (first_name, last_name, email, phone, student_code, career, semester, birth_date, address, image_url, active)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`;

        const [result] = await db.query(query, [
            first_name,
            last_name,
            email,
            phone || null,
            student_code,
            career || null,
            semester || null,
            birth_date || null,
            address || null,
            image_url,
            activeValue  // ← USAR EL VALOR CONVERTIDO
        ]);

        res.status(201).json({
            success: true,
            message: 'Estudiante creado exitosamente',
            data: {
                id: result.insertId,
                first_name,
                last_name,
                student_code,
                image_url
            }
        });
    } catch (error) {
        console.error('Error al crear estudiante:', error);

        if (error.code === 'ER_DUP_ENTRY') {
            return res.status(400).json({
                success: false,
                message: 'El email o código de estudiante ya existe'
            });
        }

        res.status(500).json({
            success: false,
            message: 'Error al crear estudiante'
        });
    }
};

// Actualizar estudiante
exports.update = async (req, res) => {
    try {
        const { id } = req.params;
        const { first_name, last_name, email, phone, student_code, career, semester, birth_date, address, active } = req.body;

        // Verificar si el estudiante existe
        const [existing] = await db.query('SELECT * FROM students WHERE id = ?', [id]);
        if (existing.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Estudiante no encontrado'
            });
        }

        // Validaciones
        if (!first_name || !last_name || !email || !student_code) {
            return res.status(400).json({
                success: false,
                message: 'Nombre, apellido, email y código son requeridos'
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

        // CONVERTIR active a 0 o 1
        const activeValue = active === 'false' || active === false || active === '0' ? 0 : 1;

        const query = `UPDATE students SET 
      first_name = ?, 
      last_name = ?, 
      email = ?, 
      phone = ?,
      student_code = ?, 
      career = ?, 
      semester = ?,
      birth_date = ?,
      address = ?,
      image_url = ?,
      active = ? 
      WHERE id = ?`;

        await db.query(query, [
            first_name,
            last_name,
            email,
            phone || null,
            student_code,
            career || null,
            semester || null,
            birth_date || null,
            address || null,
            image_url,
            activeValue,  // ← USAR EL VALOR CONVERTIDO
            id
        ]);

        res.json({
            success: true,
            message: 'Estudiante actualizado exitosamente',
            data: {
                id,
                first_name,
                last_name,
                student_code,
                image_url
            }
        });
    } catch (error) {
        console.error('Error al actualizar estudiante:', error);

        if (error.code === 'ER_DUP_ENTRY') {
            return res.status(400).json({
                success: false,
                message: 'El email o código de estudiante ya existe'
            });
        }

        res.status(500).json({
            success: false,
            message: 'Error al actualizar estudiante'
        });
    }
};

// Eliminar estudiante
exports.delete = async (req, res) => {
    try {
        const { id } = req.params;

        // Verificar si el estudiante existe
        const [existing] = await db.query('SELECT * FROM students WHERE id = ?', [id]);
        if (existing.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Estudiante no encontrado'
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

        await db.query('DELETE FROM students WHERE id = ?', [id]);

        res.json({
            success: true,
            message: 'Estudiante eliminado exitosamente'
        });
    } catch (error) {
        console.error('Error al eliminar estudiante:', error);
        res.status(500).json({
            success: false,
            message: 'Error al eliminar estudiante'
        });
    }
};
