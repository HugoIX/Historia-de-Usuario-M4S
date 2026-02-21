CREATE DATABASE gestion_academica_universidad;
USE gestion_academica_universidad;

CREATE TABLE docentes (
    id_docente INT AUTO_INCREMENT PRIMARY KEY,
    nombre_completo VARCHAR(100) NOT NULL,
    correo_institucional VARCHAR(100) UNIQUE NOT NULL,
    departamento_academico VARCHAR(50) NOT NULL,
    anios_experiencia INT CHECK (anios_experiencia >= 0)
);

CREATE TABLE estudiantes (
    id_estudiante INT AUTO_INCREMENT PRIMARY KEY,
    nombre_completo VARCHAR(100) NOT NULL,
    correo_electronico VARCHAR(100) UNIQUE NOT NULL,
    genero CHAR(1),
    identificacion VARCHAR(20) UNIQUE NOT NULL,
    carrera VARCHAR(50) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    fecha_ingreso DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE cursos (
    id_curso INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    codigo VARCHAR(20) UNIQUE NOT NULL,
    creditos INT CHECK (creditos > 0),
    semestre INT NOT NULL,
    id_docente INT,
    CONSTRAINT FK_Docente_Curso FOREIGN KEY (id_docente) 
        REFERENCES docentes(id_docente) ON DELETE SET NULL
);

CREATE TABLE inscripciones (
    id_inscripcion INT AUTO_INCREMENT PRIMARY KEY,
    id_estudiante INT NOT NULL,
    id_curso INT NOT NULL,
    fecha_inscripcion DATE DEFAULT (CURRENT_DATE),
    calificacion_final DECIMAL(3,2) CHECK (calificacion_final BETWEEN 0 AND 5),
    CONSTRAINT FK_Estudiante_Insc FOREIGN KEY (id_estudiante) REFERENCES estudiantes(id_estudiante) ON DELETE CASCADE,
    CONSTRAINT FK_Curso_Insc FOREIGN KEY (id_curso) REFERENCES cursos(id_curso) ON DELETE CASCADE
);

SELECT id_curso, AVG(calificacion_final) AS promedio_curso
FROM inscripciones
GROUP BY id_curso;

SELECT id_estudiante, COUNT(*) as total_cursos
FROM inscripciones
GROUP BY id_estudiante
HAVING COUNT(*) > 1;

ALTER TABLE estudiantes ADD COLUMN estado_academico VARCHAR(20) DEFAULT 'Activo';

CREATE VIEW vista_historial_academico AS
SELECT 
    e.nombre_completo AS estudiante, 
    c.nombre AS curso, 
    d.nombre_completo AS docente, 
    c.semestre, 
    i.calificacion_final
FROM inscripciones i
JOIN estudiantes e ON i.id_estudiante = e.id_estudiante
JOIN cursos c ON i.id_curso = c.id_curso
JOIN docentes d ON c.id_docente = d.id_docente;

CREATE ROLE revisor_academico;
GRANT SELECT ON vista_historial_academico TO revisor_academico;
REVOKE UPDATE, INSERT, DELETE ON inscripciones FROM revisor_academico;

START TRANSACTION; -- Inicia BEGIN

SAVEPOINT antes_de_actualizar;

UPDATE inscripciones SET calificacion_final = 4.5 WHERE id_inscripcion = 1;

COMMIT;

INSERT INTO docentes (nombre_completo, correo_institucional, departamento_academico, anios_experiencia) VALUES
('Carlos Ruiz', 'cruiz@universidad.edu', 'Ingeniería', 10),
('Ana Maria Lopez', 'alopez@universidad.edu', 'Ciencias Exactas', 4),
('Roberto Gomez', 'rgomez@universidad.edu', 'Humanidades', 12);

INSERT INTO estudiantes (nombre_completo, correo_electronico, genero, identificacion, carrera, fecha_nacimiento, fecha_ingreso) VALUES
('Camila Rodriguez', 'camila@mail.com', 'F', '102030', 'Sistemas', '2002-05-15', '2023-01-20'),
('Juan Perez', 'juanp@mail.com', 'M', '405060', 'Sistemas', '2001-11-02', '2023-01-20'),
('Elena Torres', 'elena@mail.com', 'F', '708090', 'Matemáticas', '2003-03-10', '2023-06-15'),
('Diego Sanchez', 'diego@mail.com', 'M', '112233', 'Filosofía', '2000-08-25', '2022-01-10'),
('Sofia Castro', 'sofia@mail.com', 'F', '445566', 'Sistemas', '2002-12-30', '2023-06-15');

INSERT INTO cursos (nombre, codigo, creditos, semestre, id_docente) VALUES
('Bases de Datos I', 'BD101', 4, 3, 1),
('Programación Web', 'PW202', 3, 2, 1),
('Cálculo Diferencial', 'CAL101', 4, 1, 2),
('Ética Profesional', 'ETI505', 2, 5, 3);

INSERT INTO inscripciones (id_estudiante, id_curso, calificacion_final) VALUES
(1, 1, 4.5), (1, 2, 3.8), 
(2, 1, 3.2), (2, 3, 4.0),
(3, 3, 2.5),            
(4, 4, 4.8),             
(5, 1, 3.9), (5, 2, 4.2); 

SELECT e.nombre_completo, AVG(i.calificacion_final) as promedio_personal
FROM estudiantes e
JOIN inscripciones i ON e.id_estudiante = i.id_estudiante
GROUP BY e.id_estudiante
HAVING AVG(i.calificacion_final) > (SELECT AVG(calificacion_final) FROM inscripciones);

SELECT DISTINCT carrera 
FROM estudiantes 
WHERE id_estudiante IN (
    SELECT id_estudiante 
    FROM inscripciones i
    JOIN cursos c ON i.id_curso = c.id_curso
    WHERE c.semestre >= 2
);

CREATE USER 'revisor_academico'@'localhost' IDENTIFIED BY 'Password123*';
GRANT SELECT ON gestion_academica_universidad.vista_historial_academico TO 'revisor_academico'@'localhost';

