// Espera a que el formulario sea enviado (cuando se hace clic en el botón)
document.getElementById('quiz-form').addEventListener('submit', function(evento) {
    // Previene que la página se recargue, que es el comportamiento por defecto del formulario
    evento.preventDefault();

    // 1. DEFINIR LAS RESPUESTAS CORRECTAS
    const respuestasCorrectas = {
        pregunta1: 'b', // Bogotá
        pregunta2: 'a', // Oxígeno
        pregunta3: 'c'  // 6
    };

    // 2. CALCULAR EL PUNTAJE
    let puntaje = 0;
    const totalPreguntas = Object.keys(respuestasCorrectas).length;

    // Recorremos las respuestas correctas para comparar con las del usuario
    for (const pregunta in respuestasCorrectas) {
        // Buscamos la respuesta que el usuario seleccionó para esa pregunta
        const respuestaUsuario = document.querySelector(`input[name="${pregunta}"]:checked`);
        
        // Si el usuario respondió y su respuesta es la correcta, sumamos un punto
        if (respuestaUsuario && respuestaUsuario.value === respuestasCorrectas[pregunta]) {
            puntaje++;
        }
    }

    // 3. MOSTRAR EL RESULTADO EN PANTALLA
    const elementoResultado = document.getElementById('resultado');
    elementoResultado.textContent = `Tu puntaje es: ${puntaje} de ${totalPreguntas}`;
    
    // 4. GUARDAR EL PUNTAJE (SIMULACIÓN)
    // ¡Esta es la parte clave que se conecta con tu base de datos!
    // Necesitaríamos saber el ID del estudiante y el ID de este quiz (level_id)
    const idEstudiante = 123; // Ejemplo: ID del estudiante que inició sesión
    const idNivel = 45;      // Ejemplo: ID de este quiz en la tabla library_levels
    
    guardarPuntajeEnLaBaseDeDatos(idEstudiante, idNivel, puntaje);
});


/**
 * Esta función SIMULA cómo se enviarían los datos a tu servidor y luego a la base de datos.
 * @param {number} studentId - El ID del estudiante.
 * @param {number} levelId - El ID del nivel o quiz.
 * @param {number} score - El puntaje obtenido.
 */
function guardarPuntajeEnLaBaseDeDatos(studentId, levelId, score) {
    
    // En una aplicación real, aquí usarías `fetch()` para enviar los datos a tu backend.
    const datosParaGuardar = {
        student_id: studentId,
        level_id: levelId,
        score: score
    };

    console.log("Enviando los siguientes datos al servidor (simulación):", datosParaGuardar);
    
    // EJEMPLO DE CÓMO SERÍA EN LA VIDA REAL CON FETCH:
    /*
    fetch('/api/guardar-progreso', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify(datosParaGuardar)
    })
    .then(response => response.json())
    .then(data => {
        console.log("Respuesta del servidor:", data.message);
    })
    .catch(error => {
        console.error("Error al guardar el puntaje:", error);
    });
    */
    
    // Tu backend recibiría estos datos y ejecutaría un comando SQL como:
    // INSERT INTO student_progress (student_id, level_id, score) VALUES (123, 45, puntaje);
    
    console.log("El backend ejecutaría una consulta SQL para insertar estos datos en la tabla 'student_progress'.");
}