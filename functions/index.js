const { onUserCreated } = require("firebase-functions/v2/auth");
const admin = require("firebase-admin");

admin.initializeApp();

// Dominio institucional permitido
const allowedDomain = "@tecsup.edu.pe";

// Función que se dispara antes de crear un usuario
exports.validateInstitutionalEmail = onUserCreated((event) => {
  const user = event.data;
  
  if (!user.email.endsWith(allowedDomain)) {
    console.log(`Intento de registro con correo no permitido: ${user.email}`);
    
    // Eliminar el usuario inmediatamente si no es institucional
    return admin.auth().deleteUser(user.uid)
      .then(() => console.log(`Usuario ${user.uid} eliminado por dominio no permitido.`))
      .catch((err) => console.error("Error eliminando usuario:", err));
  }

  console.log(`Usuario permitido: ${user.email}`);
});
