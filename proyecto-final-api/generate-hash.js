const bcrypt = require('bcrypt');

async function generateHash() {
    const password = 'admin123';
    const hash = await bcrypt.hash(password, 10);

    console.log('===============================================');
    console.log('Password:', password);
    console.log('Hash:    ', hash);
    console.log('===============================================');
    console.log('\nSQL para actualizar:');
    console.log(`UPDATE users SET password = '${hash}' WHERE username = 'admin';`);
    console.log(`UPDATE users SET password = '${hash}' WHERE username = 'estudiante';`);
}

generateHash().catch(console.error);
