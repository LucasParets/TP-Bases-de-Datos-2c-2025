-- =============================================
-- SCRIPT DE CREACIÓN DEL MODELO TRANSACCIONAL
-- Grupo: DBUGGERS
-- =============================================

-- Crear el esquema del grupo
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'DBUGGERS')
BEGIN
    EXEC('CREATE SCHEMA [DBUGGERS]')
END
GO

-- =========================
-- TABLAS PRINCIPALES
-- =========================

-- Tabla Provincia
CREATE TABLE [DBUGGERS].Provincia (
    id_provincia INT IDENTITY(1,1) PRIMARY KEY,
    nombreProvincia VARCHAR(100) NOT NULL UNIQUE
);
GO

-- Tabla Localidad
CREATE TABLE [DBUGGERS].Localidad (
    id_localidad INT IDENTITY(1,1) PRIMARY KEY,
    id_provincia INT NOT NULL,
    nombreLocalidad VARCHAR(100) NOT NULL,
    CONSTRAINT FK_Localidad_Provincia FOREIGN KEY(id_provincia) REFERENCES [DBUGGERS].Provincia(id_provincia),
    CONSTRAINT UQ_Localidad_Provincia UNIQUE (id_provincia, nombreLocalidad)
);
GO

-- Tabla Institución
CREATE TABLE [DBUGGERS].Institucion (
    id_institucion INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    razonSocial VARCHAR(150) NOT NULL UNIQUE,
    cuit VARCHAR(20) NOT NULL UNIQUE
);
GO

-- Tabla Sede
CREATE TABLE [DBUGGERS].Sede (
    id_sede INT IDENTITY(1,1) PRIMARY KEY,
    id_institucion INT NOT NULL,
    id_provincia INT NOT NULL,
    id_localidad INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    telefono VARCHAR(20),
    mail VARCHAR(100),
    CONSTRAINT FK_Sede_Institucion FOREIGN KEY(id_institucion) REFERENCES [DBUGGERS].Institucion(id_institucion),
    CONSTRAINT FK_Sede_Provincia FOREIGN KEY(id_provincia) REFERENCES [DBUGGERS].Provincia(id_provincia),
    CONSTRAINT FK_Sede_Localidad FOREIGN KEY(id_localidad) REFERENCES [DBUGGERS].Localidad(id_localidad),
    CONSTRAINT UQ_Sede_Institucion_Nombre UNIQUE (id_institucion, nombre)
);
GO

-- Tabla Profesor
CREATE TABLE [DBUGGERS].Profesor (
    id_profesor INT IDENTITY(1,1) PRIMARY KEY,
    id_provincia INT,
    id_localidad INT,
    dni VARCHAR(20) UNIQUE NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    fechaNacimiento DATE,
    mail VARCHAR(100),
    direccion VARCHAR(100),
    telefono VARCHAR(20),
    CONSTRAINT FK_Profesor_Provincia FOREIGN KEY(id_provincia) REFERENCES [DBUGGERS].Provincia(id_provincia),
    CONSTRAINT FK_Profesor_Localidad FOREIGN KEY(id_localidad) REFERENCES [DBUGGERS].Localidad(id_localidad)
);
GO

-- Tabla Alumno
CREATE TABLE [DBUGGERS].Alumno (
    id_alumno INT IDENTITY(1,1) PRIMARY KEY,
    id_provincia INT,
    id_localidad INT,
    legajo VARCHAR(50) UNIQUE NOT NULL,
    dni VARCHAR(20) UNIQUE NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    fechaNacimiento DATE,
    mail VARCHAR(100),
    direccion VARCHAR(100),
    telefono VARCHAR(20),
    CONSTRAINT FK_Alumno_Provincia FOREIGN KEY(id_provincia) REFERENCES [DBUGGERS].Provincia(id_provincia),
    CONSTRAINT FK_Alumno_Localidad FOREIGN KEY(id_localidad) REFERENCES [DBUGGERS].Localidad(id_localidad)
);
GO

-- Tabla Módulo
CREATE TABLE [DBUGGERS].Modulo (
    id_modulo INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion VARCHAR(150)
);
GO

-- Tabla Horario Curso
CREATE TABLE [DBUGGERS].HorarioCurso (
    id_horarioCurso INT IDENTITY(1,1) PRIMARY KEY,
    turno VARCHAR(20) NOT NULL UNIQUE
);
GO

-- Tabla Día
CREATE TABLE [DBUGGERS].Dia (
    dia VARCHAR(10) PRIMARY KEY
);
GO

-- Tabla DíaCurso (Tabla puente)
CREATE TABLE [DBUGGERS].DiaCurso (
    id_horarioCurso INT NOT NULL,
    dia VARCHAR(10) NOT NULL,
    PRIMARY KEY(id_horarioCurso, dia),
    CONSTRAINT FK_DiaCurso_HorarioCurso FOREIGN KEY(id_horarioCurso) REFERENCES [DBUGGERS].HorarioCurso(id_horarioCurso),
    CONSTRAINT FK_DiaCurso_Dia FOREIGN KEY(dia) REFERENCES [DBUGGERS].Dia(dia)
);
GO

-- Tabla PeriodoCurso
CREATE TABLE [DBUGGERS].PeriodoCurso (
    id_periodoCurso INT IDENTITY(1,1) PRIMARY KEY,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NOT NULL,
    duracionMeses AS DATEDIFF(MONTH, fechaInicio, fechaFin),
    CONSTRAINT CHK_PeriodoCurso_Fechas CHECK (fechaInicio < fechaFin)
);
GO

-- Tabla Curso
CREATE TABLE [DBUGGERS].Curso (
    id_curso INT IDENTITY(1,1) PRIMARY KEY,
    id_profesor INT NOT NULL,
    id_modulo INT NOT NULL,
    id_horarioCurso INT NOT NULL,
    id_periodoCurso INT NOT NULL,
    codigo VARCHAR(50) UNIQUE NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(200),
    categoria VARCHAR(20),
    precioMensual DECIMAL(12,2) NOT NULL,
    CONSTRAINT FK_Curso_Profesor FOREIGN KEY(id_profesor) REFERENCES [DBUGGERS].Profesor(id_profesor),
    CONSTRAINT FK_Curso_Modulo FOREIGN KEY(id_modulo) REFERENCES [DBUGGERS].Modulo(id_modulo),
    CONSTRAINT FK_Curso_HorarioCurso FOREIGN KEY(id_horarioCurso) REFERENCES [DBUGGERS].HorarioCurso(id_horarioCurso),
    CONSTRAINT FK_Curso_Periodo FOREIGN KEY(id_periodoCurso) REFERENCES [DBUGGERS].PeriodoCurso(id_periodoCurso),
    CONSTRAINT CHK_Curso_Precio CHECK (precioMensual >= 0)
);
GO

-- Tabla Sede_Curso (Tabla puente)
CREATE TABLE [DBUGGERS].Sede_Curso (
    id_sede INT NOT NULL,
    id_curso INT NOT NULL,
    PRIMARY KEY(id_sede, id_curso),
    CONSTRAINT FK_SedeCurso_Sede FOREIGN KEY(id_sede) REFERENCES [DBUGGERS].Sede(id_sede),
    CONSTRAINT FK_SedeCurso_Curso FOREIGN KEY(id_curso) REFERENCES [DBUGGERS].Curso(id_curso)
);
GO

-- Tabla TrabajoPractico
CREATE TABLE [DBUGGERS].TrabajoPractico (
    id_trabajoPractico INT IDENTITY(1,1) PRIMARY KEY,
    id_curso INT NOT NULL,
    id_alumno INT NOT NULL,	
    nota DECIMAL(4,2),
    fechaEvaluacion DATE,
    CONSTRAINT FK_TrabajoPractico_Curso FOREIGN KEY(id_curso) REFERENCES [DBUGGERS].Curso(id_curso),
 CONSTRAINT FK_TrabajoPractico_Alumno FOREIGN KEY(id_alumno) REFERENCES [DBUGGERS].Alumno(id_alumno),
CONSTRAINT CHK_TrabajoPractico_Nota CHECK (nota IS NULL OR (nota BETWEEN 0 AND 10))
);
GO


-- Tabla Inscripción
CREATE TABLE [DBUGGERS].Inscripcion (
    id_inscripcion INT IDENTITY(1,1) PRIMARY KEY,
    id_alumno INT NOT NULL,
    id_curso INT NOT NULL,
    numero VARCHAR(50) UNIQUE NOT NULL,
    fecha DATE NOT NULL,
    estado VARCHAR(20) NOT NULL,
    fechaRespuesta DATE,
    CONSTRAINT FK_Inscripcion_Alumno FOREIGN KEY(id_alumno) REFERENCES [DBUGGERS].Alumno(id_alumno),
    CONSTRAINT FK_Inscripcion_Curso FOREIGN KEY(id_curso) REFERENCES [DBUGGERS].Curso(id_curso),
    CONSTRAINT CHK_Inscripcion_Fecha CHECK (fecha <= GETDATE()),
    CONSTRAINT CHK_Inscripcion_Estado CHECK (estado IN ('Confirmada', 'Rechazada'))
);
GO

-- Tabla Evaluación Curso
CREATE TABLE [DBUGGERS].EvaluacionCurso (
    id_evaluacion INT IDENTITY(1,1) PRIMARY KEY,
    id_curso INT NOT NULL,
    id_modulo INT NOT NULL,
    fecha DATE NOT NULL,
    instancia VARCHAR(20),
    CONSTRAINT FK_EvaluacionCurso_Curso FOREIGN KEY(id_curso) REFERENCES [DBUGGERS].Curso(id_curso),
    CONSTRAINT FK_EvaluacionCurso_Modulo FOREIGN KEY(id_modulo) REFERENCES [DBUGGERS].Modulo(id_modulo)
);
GO

-- Tabla AlumnoEvaluación
CREATE TABLE [DBUGGERS].AlumnoEvaluacion (
    id_alumno INT NOT NULL,
    id_evaluacion INT NOT NULL,
    nota DECIMAL(4,2),
    presente BIT NOT NULL DEFAULT 0,
    PRIMARY KEY(id_alumno, id_evaluacion),
    CONSTRAINT FK_AlumnoEvaluacion_Alumno FOREIGN KEY(id_alumno) REFERENCES [DBUGGERS].Alumno(id_alumno),
    CONSTRAINT FK_AlumnoEvaluacion_Evaluacion FOREIGN KEY(id_evaluacion) REFERENCES [DBUGGERS].EvaluacionCurso(id_evaluacion),
    CONSTRAINT CHK_AlumnoEvaluacion_Nota CHECK (nota IS NULL OR (nota BETWEEN 0 AND 10))
);
GO

-- Tabla Final
CREATE TABLE [DBUGGERS].Final (
    id_final INT IDENTITY(1,1) PRIMARY KEY,
    id_curso INT NOT NULL,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    descripcion VARCHAR(100),
    CONSTRAINT FK_Final_Curso FOREIGN KEY(id_curso) REFERENCES [DBUGGERS].Curso(id_curso)
);
GO

-- Tabla Inscripción Final
CREATE TABLE [DBUGGERS].InscripcionFinal (
    id_inscripcionFinal INT IDENTITY(1,1) PRIMARY KEY,
    id_alumno INT NOT NULL,
    id_final INT NOT NULL,
    fecha DATE NOT NULL,
    numero VARCHAR(50) UNIQUE NOT NULL,
    CONSTRAINT FK_InscripcionFinal_Alumno FOREIGN KEY(id_alumno) REFERENCES [DBUGGERS].Alumno(id_alumno),
    CONSTRAINT FK_InscripcionFinal_Final FOREIGN KEY(id_final) REFERENCES [DBUGGERS].Final(id_final)
);
GO

-- Tabla Evaluación Final
CREATE TABLE [DBUGGERS].EvaluacionFinal (
    id_alumno INT NOT NULL,
    id_profesor INT NOT NULL,
    id_final INT NOT NULL,
    nota DECIMAL(4,2),
    presente BIT NOT NULL DEFAULT 0, 
    CONSTRAINT FK_EvaluacionFinal_Alumno FOREIGN KEY(id_alumno) REFERENCES [DBUGGERS].Alumno(id_alumno),
    CONSTRAINT FK_EvaluacionFinal_Profesor FOREIGN KEY(id_profesor) REFERENCES [DBUGGERS].Profesor(id_profesor),
    CONSTRAINT FK_EvaluacionFinal_Final FOREIGN KEY(id_final) REFERENCES [DBUGGERS].Final(id_final),
    CONSTRAINT CHK_EvaluacionFinal_Nota CHECK (nota IS NULL OR (nota BETWEEN 0 AND 10))
);
GO

-- Tabla Periodo
CREATE TABLE [DBUGGERS].Periodo (
    id_periodo INT IDENTITY(1,1) PRIMARY KEY,
    anio INT NOT NULL,
    mes INT NOT NULL,
    CONSTRAINT UQ_Periodo_Anio_Mes UNIQUE (anio, mes),
    CONSTRAINT CHK_Periodo_Mes CHECK (mes BETWEEN 1 AND 12),
    CONSTRAINT CHK_Periodo_Anio CHECK (anio > 2000)
);
GO

-- Tabla Factura
CREATE TABLE [DBUGGERS].Factura (
    id_factura INT IDENTITY(1,1) PRIMARY KEY,
    id_alumno INT NOT NULL,
    numero VARCHAR(50) UNIQUE NOT NULL,
    fechaEmision DATE NOT NULL,
    fechaVencimiento DATE NOT NULL,
    importeTotal DECIMAL(12,2) NOT NULL,
    CONSTRAINT FK_Factura_Alumno FOREIGN KEY(id_alumno) REFERENCES [DBUGGERS].Alumno(id_alumno),
    CONSTRAINT CHK_Factura_Fechas CHECK (fechaEmision <= fechaVencimiento),
    CONSTRAINT CHK_Factura_Importe CHECK (importeTotal >= 0)
);
GO

-- Tabla Detalle Factura
CREATE TABLE [DBUGGERS].DetalleFactura (
    id_detalleFactura INT IDENTITY(1,1) PRIMARY KEY,
    id_factura INT NOT NULL,
    id_curso INT NOT NULL,
    id_periodo INT NOT NULL,
    importe DECIMAL(12,2) NOT NULL,
    CONSTRAINT FK_DetalleFactura_Factura FOREIGN KEY(id_factura) REFERENCES [DBUGGERS].Factura(id_factura),
    CONSTRAINT FK_DetalleFactura_Curso FOREIGN KEY(id_curso) REFERENCES [DBUGGERS].Curso(id_curso),
    CONSTRAINT FK_DetalleFactura_Periodo FOREIGN KEY(id_periodo) REFERENCES [DBUGGERS].Periodo(id_periodo),
    CONSTRAINT CHK_DetalleFactura_Importe CHECK (importe >= 0)
);
GO

-- Tabla Pago
CREATE TABLE [DBUGGERS].Pago (
    id_pago INT IDENTITY(1,1) PRIMARY KEY,
    id_factura INT NOT NULL,
    fecha DATE NOT NULL,
    importe DECIMAL(12,2) NOT NULL,
    medioPago VARCHAR(20) NOT NULL,
    CONSTRAINT FK_Pago_Factura FOREIGN KEY(id_factura) REFERENCES [DBUGGERS].Factura(id_factura),
    CONSTRAINT CHK_Pago_Importe CHECK (importe >= 0)
);
GO

-- Tabla Encuesta
CREATE TABLE [DBUGGERS].Encuesta (
    id_encuesta INT IDENTITY(1,1) PRIMARY KEY,
    id_curso INT NOT NULL,
    fechaRegistro DATE NOT NULL,
    observacion VARCHAR(200),
    pregunta1 VARCHAR(200),
    nota1 DECIMAL(4,2),
    pregunta2 VARCHAR(200),
    nota2 DECIMAL(4,2),
    pregunta3 VARCHAR(200),
    nota3 DECIMAL(4,2),
    pregunta4 VARCHAR(200),
    nota4 DECIMAL(4,2),
    CONSTRAINT FK_Encuesta_Curso FOREIGN KEY(id_curso) REFERENCES [DBUGGERS].Curso(id_curso),
    CONSTRAINT CHK_Encuesta_Notas CHECK (
        (nota1 IS NULL OR nota1 BETWEEN 0 AND 10) AND
        (nota2 IS NULL OR nota2 BETWEEN 0 AND 10) AND
        (nota3 IS NULL OR nota3 BETWEEN 0 AND 10) AND
        (nota4 IS NULL OR nota4 BETWEEN 0 AND 10)
    )
);
GO

-- =========================
-- ÍNDICES PARA MEJOR PERFORMANCE
-- =========================

-- Índices para búsquedas frecuentes
CREATE INDEX IX_Alumno_DNI ON [DBUGGERS].Alumno(dni);
CREATE INDEX IX_Alumno_Legajo ON [DBUGGERS].Alumno(legajo);
CREATE INDEX IX_Profesor_DNI ON [DBUGGERS].Profesor(dni);
CREATE INDEX IX_Inscripcion_Fecha ON [DBUGGERS].Inscripcion(fecha);
CREATE INDEX IX_Factura_Numero ON [DBUGGERS].Factura(numero);
CREATE INDEX IX_Curso_Codigo ON [DBUGGERS].Curso(codigo);
CREATE INDEX IX_Pago_Fecha ON [DBUGGERS].Pago(fecha);

-- Índices para foreign keys
CREATE INDEX IX_Localidad_Provincia ON [DBUGGERS].Localidad(id_provincia);
CREATE INDEX IX_Sede_Institucion ON [DBUGGERS].Sede(id_institucion);
CREATE INDEX IX_Sede_Ubicacion ON [DBUGGERS].Sede(id_provincia, id_localidad);
CREATE INDEX IX_Curso_Profesor ON [DBUGGERS].Curso(id_profesor);
CREATE INDEX IX_Inscripcion_Alumno ON [DBUGGERS].Inscripcion(id_alumno);
CREATE INDEX IX_Inscripcion_Curso ON [DBUGGERS].Inscripcion(id_curso);
CREATE INDEX IX_TrabajoPractico_Curso ON [DBUGGERS].TrabajoPractico(id_curso);
CREATE INDEX IX_TrabajoPractico_Alumno ON [DBUGGERS].TrabajoPractico(id_alumno);
GO

-- =========================
-- STORED PROCEDURES PARA MIGRACIÓN
-- =========================

-- Procedimiento para migrar Provincias
CREATE PROCEDURE [DBUGGERS].Migrar_Provincias
AS
BEGIN
    INSERT INTO [DBUGGERS].Provincia (nombreProvincia)
    SELECT DISTINCT Sede_Provincia
    FROM gd_esquema.Maestra
    WHERE Sede_Provincia IS NOT NULL
    
    UNION
    
    SELECT DISTINCT Profesor_Provincia
    FROM gd_esquema.Maestra
    WHERE Profesor_Provincia IS NOT NULL
    
    UNION
    
    SELECT DISTINCT Alumno_Provincia
    FROM gd_esquema.Maestra
    WHERE Alumno_Provincia IS NOT NULL;
END
GO

-- Procedimiento para migrar Localidades
CREATE PROCEDURE [DBUGGERS].Migrar_Localidades
AS
BEGIN
    INSERT INTO [DBUGGERS].Localidad (id_provincia, nombreLocalidad)
    SELECT DISTINCT p.id_provincia, m.Sede_Localidad
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Provincia p ON m.Sede_Provincia = p.nombreProvincia
    WHERE m.Sede_Localidad IS NOT NULL
    
    UNION
    
    SELECT DISTINCT p.id_provincia, m.Profesor_Localidad
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Provincia p ON m.Profesor_Provincia = p.nombreProvincia
    WHERE m.Profesor_Localidad IS NOT NULL
    
    UNION
    
    SELECT DISTINCT p.id_provincia, m.Alumno_Localidad
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Provincia p ON m.Alumno_Provincia = p.nombreProvincia
    WHERE m.Alumno_Localidad IS NOT NULL;
END
GO

-- Procedimiento para migrar Instituciones
CREATE PROCEDURE [DBUGGERS].Migrar_Instituciones
AS
BEGIN
    INSERT INTO [DBUGGERS].Institucion (nombre, razonSocial, cuit)
    SELECT DISTINCT 
        Institucion_Nombre,
        Institucion_RazonSocial,
        Institucion_Cuit
    FROM gd_esquema.Maestra
    WHERE Institucion_Nombre IS NOT NULL;
END
GO

-- Procedimiento para migrar Sedes
CREATE PROCEDURE [DBUGGERS].Migrar_Sedes
AS
BEGIN
    INSERT INTO [DBUGGERS].Sede (
        id_institucion, 
        id_provincia, 
        id_localidad,
        nombre, 
        direccion, 
        telefono, 
        mail
    )
    SELECT DISTINCT
        i.id_institucion,
        p.id_provincia,
        l.id_localidad,
        m.Sede_Nombre,
        m.Sede_Direccion,
        m.Sede_Telefono,
        m.Sede_Mail
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Institucion i ON m.Institucion_Nombre = i.nombre
    INNER JOIN [DBUGGERS].Provincia p ON m.Sede_Provincia = p.nombreProvincia
    INNER JOIN [DBUGGERS].Localidad l ON m.Sede_Localidad = l.nombreLocalidad AND l.id_provincia = p.id_provincia
    WHERE m.Sede_Nombre IS NOT NULL;
END
GO

-- Procedimiento para migrar Profesores
CREATE PROCEDURE [DBUGGERS].Migrar_Profesores
AS
BEGIN
    INSERT INTO [DBUGGERS].Profesor (
        id_provincia,
        id_localidad,
        dni,
        nombre,
        apellido,
        fechaNacimiento,
        mail,
        direccion,
        telefono
    )
    SELECT DISTINCT
        p.id_provincia,
        l.id_localidad,
        m.Profesor_Dni,
        m.Profesor_nombre,
        m.Profesor_Apellido,
        m.Profesor_FechaNacimiento,
        m.Profesor_Mail,
        m.Profesor_Direccion,
        m.Profesor_Telefono
    FROM gd_esquema.Maestra m
    LEFT JOIN [DBUGGERS].Provincia p ON m.Profesor_Provincia = p.nombreProvincia
    LEFT JOIN [DBUGGERS].Localidad l ON m.Profesor_Localidad = l.nombreLocalidad AND l.id_provincia = p.id_provincia
    WHERE m.Profesor_Dni IS NOT NULL;
END
GO

-- Procedimiento para migrar Alumnos
CREATE PROCEDURE [DBUGGERS].Migrar_Alumnos
AS
BEGIN
    INSERT INTO [DBUGGERS].Alumno (
        id_provincia,
        id_localidad,
        legajo,
        dni,
        nombre,
        apellido,
        fechaNacimiento,
        mail,
        direccion,
        telefono
    )
    SELECT DISTINCT
        p.id_provincia,
        l.id_localidad,
        m.Alumno_Legajo,
        m.Alumno_Dni,
        m.Alumno_Nombre,
        m.Alumno_Apellido,
        m.Alumno_FechaNacimiento,
        m.Alumno_Mail,
        m.Alumno_Direccion,
        m.Alumno_Telefono
    FROM gd_esquema.Maestra m
    LEFT JOIN [DBUGGERS].Provincia p ON m.Alumno_Provincia = p.nombreProvincia
    LEFT JOIN [DBUGGERS].Localidad l ON m.Alumno_Localidad = l.nombreLocalidad AND l.id_provincia = p.id_provincia
    WHERE m.Alumno_Dni IS NOT NULL;
END
GO

-- Procedimiento para migrar Módulos
CREATE PROCEDURE [DBUGGERS].Migrar_Modulos
AS
BEGIN
    INSERT INTO [DBUGGERS].Modulo (nombre, descripcion)
    SELECT DISTINCT Modulo_Nombre, Modulo_Descripcion
    FROM gd_esquema.Maestra
    WHERE Modulo_Nombre IS NOT NULL;
END
GO

-- Procedimiento para migrar Horarios y Días
CREATE PROCEDURE [DBUGGERS].Migrar_Horarios_Dias
AS
BEGIN
    -- Insertar turnos únicos
    INSERT INTO [DBUGGERS].HorarioCurso (turno)
    SELECT DISTINCT Curso_Turno
    FROM gd_esquema.Maestra
    WHERE Curso_Turno IS NOT NULL;
    
    -- Insertar días únicos
    INSERT INTO [DBUGGERS].Dia (dia)
    SELECT DISTINCT Curso_Dia
    FROM gd_esquema.Maestra
    WHERE Curso_Dia IS NOT NULL;
    
    -- Relacionar horarios con días
    INSERT INTO [DBUGGERS].DiaCurso (id_horarioCurso, dia)
    SELECT DISTINCT hc.id_horarioCurso, m.Curso_Dia
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].HorarioCurso hc ON m.Curso_Turno = hc.turno
    WHERE m.Curso_Dia IS NOT NULL;
END
GO

-- Procedimiento para migrar Periodos Curso
CREATE PROCEDURE [DBUGGERS].Migrar_Periodos_Curso
AS
BEGIN
    INSERT INTO [DBUGGERS].PeriodoCurso (fechaInicio, fechaFin)
    SELECT DISTINCT Curso_FechaInicio, Curso_FechaFin
    FROM gd_esquema.Maestra
    WHERE Curso_FechaInicio IS NOT NULL AND Curso_FechaFin IS NOT NULL;
END
GO

-- Procedimiento para migrar Cursos
CREATE PROCEDURE [DBUGGERS].Migrar_Cursos
AS
BEGIN
    WITH CursosCTE AS (
        SELECT
            pr.id_profesor,
            mo.id_modulo,
            hc.id_horarioCurso,
            pc.id_periodoCurso,
            m.Curso_Codigo,
            m.Curso_Nombre,
            m.Curso_Descripcion,
            m.Curso_Categoria,
            m.Curso_PrecioMensual,
            ROW_NUMBER() OVER (PARTITION BY m.Curso_Codigo ORDER BY m.Curso_Codigo) AS rn
        FROM gd_esquema.Maestra m
        INNER JOIN [DBUGGERS].Profesor pr ON m.Profesor_Dni = pr.dni
        INNER JOIN [DBUGGERS].Modulo mo ON m.Modulo_Nombre = mo.nombre
        INNER JOIN [DBUGGERS].HorarioCurso hc ON m.Curso_Turno = hc.turno
        INNER JOIN [DBUGGERS].PeriodoCurso pc ON m.Curso_FechaInicio = pc.fechaInicio AND m.Curso_FechaFin = pc.fechaFin
        WHERE m.Curso_Codigo IS NOT NULL
    )
    INSERT INTO [DBUGGERS].Curso (
        id_profesor,
        id_modulo,
        id_horarioCurso,
        id_periodoCurso,
        codigo,
        nombre,
        descripcion,
        categoria,
        precioMensual
    )
    SELECT
        id_profesor,
        id_modulo,
        id_horarioCurso,
        id_periodoCurso,
        Curso_Codigo,
        Curso_Nombre,
        Curso_Descripcion,
        Curso_Categoria,
        Curso_PrecioMensual
    FROM CursosCTE
    WHERE rn = 1;
END
GO

-- Procedimiento para migrar relación Sede_Curso
CREATE PROCEDURE [DBUGGERS].Migrar_Sede_Curso
AS
BEGIN
    INSERT INTO [DBUGGERS].Sede_Curso (id_sede, id_curso)
    SELECT DISTINCT
        s.id_sede,
        c.id_curso
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Sede s ON m.Sede_Nombre = s.nombre
    INNER JOIN [DBUGGERS].Curso c ON m.Curso_Codigo = c.codigo;
END
GO

-- Procedimiento para migrar Trabajos Practicos
CREATE PROCEDURE [DBUGGERS].Migrar_TrabajosPracticos
AS
BEGIN
    INSERT INTO [DBUGGERS].TrabajoPractico (
        id_curso,
        id_alumno,
        nota,
        fechaEvaluacion
    )
    SELECT DISTINCT
        c.id_curso,
        a.id_alumno,
        m.Trabajo_Practico_Nota,
        m.Trabajo_Practico_FechaEvaluacion
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Curso c ON m.Curso_Codigo = c.codigo
    INNER JOIN [DBUGGERS].Alumno a ON m.Alumno_Dni = a.dni
    WHERE m.Trabajo_Practico_FechaEvaluacion IS NOT NULL;
END
GO


-- Procedimiento para migrar Inscripciones
CREATE PROCEDURE [DBUGGERS].Migrar_Inscripciones
AS
BEGIN
    INSERT INTO [DBUGGERS].Inscripcion (
        id_alumno,
        id_curso,
        numero,
        fecha,
        estado,
        fechaRespuesta
    )
    SELECT DISTINCT
        a.id_alumno,
        c.id_curso,
        m.Inscripcion_Numero,
        m.Inscripcion_Fecha,
        m.Inscripcion_Estado,
        m.Inscripcion_FechaRespuesta
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Alumno a ON m.Alumno_Dni = a.dni
    INNER JOIN [DBUGGERS].Curso c ON m.Curso_Codigo = c.codigo
    WHERE m.Inscripcion_Numero IS NOT NULL;
END
GO

CREATE PROCEDURE [DBUGGERS].Migrar_EvaluacionCurso
AS
BEGIN
    INSERT INTO [DBUGGERS].EvaluacionCurso (
        id_curso,
        id_modulo,
        fecha,
        instancia
    )
    SELECT DISTINCT
        c.id_curso,
        mo.id_modulo,
        m.Evaluacion_Curso_fechaEvaluacion,
        m.Evaluacion_Curso_Instancia
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Curso c ON m.Curso_Codigo = c.codigo
    INNER JOIN [DBUGGERS].Modulo mo ON m.Modulo_Nombre = mo.nombre
    WHERE m.Evaluacion_Curso_fechaEvaluacion IS NOT NULL
END
GO

CREATE PROCEDURE [DBUGGERS].Migrar_AlumnoEvaluacion
AS
BEGIN
    INSERT INTO [DBUGGERS].AlumnoEvaluacion (
        id_alumno,
        id_evaluacion,
        nota,
        presente
    )
    SELECT DISTINCT
        a.id_alumno,
        ec.id_evaluacion,
        m.Evaluacion_Curso_Nota,
        m.Evaluacion_Curso_Presente
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Alumno a ON m.Alumno_Dni = a.dni
    INNER JOIN [DBUGGERS].Curso c ON m.Curso_Codigo = c.codigo
    INNER JOIN [DBUGGERS].EvaluacionCurso ec 
        ON ec.id_curso = c.id_curso 
       AND ec.fecha = m.Evaluacion_Curso_fechaEvaluacion;
END
GO

CREATE PROCEDURE [DBUGGERS].Migrar_Final
AS
BEGIN
    INSERT INTO [DBUGGERS].Final (id_curso, fecha, hora, descripcion)
    SELECT DISTINCT
        c.id_curso,
        m.Examen_Final_Fecha,
        m.Examen_Final_Hora,
        m.Examen_Final_Descripcion
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Curso c ON m.Curso_Codigo = c.codigo
    WHERE m.Examen_Final_Fecha IS NOT NULL;
END
GO

CREATE PROCEDURE [DBUGGERS].Migrar_InscripcionFinal
AS
BEGIN
    INSERT INTO [DBUGGERS].InscripcionFinal (
        id_alumno,
        id_final,
        fecha,
        numero
    )
    SELECT DISTINCT
        a.id_alumno,
        f.id_final,
        m.Inscripcion_Final_Fecha,
        m.Inscripcion_Final_Nro
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Alumno a ON m.Alumno_Dni = a.dni
    INNER JOIN [DBUGGERS].Curso c ON m.Curso_Codigo = c.codigo
    INNER JOIN [DBUGGERS].Final f 
       ON f.id_curso = c.id_curso
       AND f.fecha = m.Examen_Final_Fecha
       AND f.hora = m.Examen_Final_Hora
    WHERE m.Inscripcion_Final_Nro IS NOT NULL;
END
GO

CREATE PROCEDURE [DBUGGERS].Migrar_EvaluacionFinal
AS
BEGIN
    INSERT INTO [DBUGGERS].EvaluacionFinal (
        id_alumno,
        id_profesor,
        id_final,
        nota,
        presente
    )
    SELECT DISTINCT
        a.id_alumno,
        p.id_profesor,
        f.id_final,
        m.Evaluacion_Final_Nota,
        COALESCE(m.Evaluacion_Final_Presente, 0)
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Alumno a ON m.Alumno_Dni = a.dni
    INNER JOIN [DBUGGERS].Profesor p ON m.Profesor_Dni = p.dni
    INNER JOIN [DBUGGERS].Curso c ON m.Curso_Codigo = c.codigo
    INNER JOIN [DBUGGERS].Final f 
        ON f.id_curso = c.id_curso
       AND f.fecha = m.Examen_Final_Fecha
    WHERE m.Evaluacion_Final_Presente IS NOT NULL;
END
GO

CREATE PROCEDURE [DBUGGERS].Migrar_Periodos
AS
BEGIN
    INSERT INTO [DBUGGERS].Periodo (anio, mes)
    SELECT DISTINCT
        m.Periodo_Anio,
        m.Periodo_Mes
    FROM gd_esquema.Maestra m
    WHERE m.Periodo_Anio IS NOT NULL AND m.Periodo_Mes IS NOT NULL;
END
GO

CREATE PROCEDURE [DBUGGERS].Migrar_Facturas
AS
BEGIN
    INSERT INTO [DBUGGERS].Factura (
        id_alumno,
        numero,
        fechaEmision,
        fechaVencimiento,
        importeTotal
    )
    SELECT DISTINCT
        a.id_alumno,
        m.Factura_Numero,
        m.Factura_FechaEmision,
        m.Factura_FechaVencimiento,
        m.Factura_Total
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Alumno a ON m.Alumno_Dni = a.dni
    WHERE m.Factura_Numero IS NOT NULL;
END
GO

CREATE PROCEDURE [DBUGGERS].Migrar_DetalleFactura
AS
BEGIN
    INSERT INTO [DBUGGERS].DetalleFactura (
        id_factura,
        id_curso,
        id_periodo,
        importe
    )
    SELECT DISTINCT
        f.id_factura,
        c.id_curso,
        p.id_periodo,
        m.Detalle_Factura_Importe
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Factura f ON m.Factura_Numero = f.numero
    INNER JOIN [DBUGGERS].Curso c ON m.Curso_Codigo = c.codigo
    INNER JOIN [DBUGGERS].Periodo p ON m.Periodo_Anio = p.anio AND m.Periodo_Mes = p.mes
    WHERE m.Detalle_Factura_Importe IS NOT NULL;
END
GO

CREATE PROCEDURE [DBUGGERS].Migrar_Pagos
AS
BEGIN
    INSERT INTO [DBUGGERS].Pago (
        id_factura,
        fecha,
        importe,
        medioPago
    )
    SELECT DISTINCT
        f.id_factura,
        m.Pago_Fecha,
        m.Pago_Importe,
        m.Pago_MedioPago
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Factura f ON m.Factura_Numero = f.numero
    WHERE m.Pago_Fecha IS NOT NULL;
END
GO

CREATE PROCEDURE [DBUGGERS].Migrar_Encuestas
AS
BEGIN
    INSERT INTO [DBUGGERS].Encuesta (
        id_curso,
        fechaRegistro,
        observacion,
        pregunta1, nota1,
        pregunta2, nota2,
        pregunta3, nota3,
        pregunta4, nota4
    )
    SELECT DISTINCT
        c.id_curso,
        m.Encuesta_FechaRegistro,
        m.Encuesta_Observacion,
        m.Encuesta_Pregunta1, m.Encuesta_Nota1,
        m.Encuesta_Pregunta2, m.Encuesta_Nota2,
        m.Encuesta_Pregunta3, m.Encuesta_Nota3,
        m.Encuesta_Pregunta4, m.Encuesta_Nota4
    FROM gd_esquema.Maestra m
    INNER JOIN [DBUGGERS].Curso c ON m.Curso_Codigo = c.codigo
    WHERE m.Encuesta_FechaRegistro IS NOT NULL;
END
GO

-- =========================
-- EJECUCIÓN DE LA MIGRACIÓN
-- =========================

BEGIN TRANSACTION;

BEGIN TRY

        EXEC [DBUGGERS].Migrar_Provincias;
        EXEC [DBUGGERS].Migrar_Localidades;
        EXEC [DBUGGERS].Migrar_Instituciones;
        EXEC [DBUGGERS].Migrar_Sedes;
        EXEC [DBUGGERS].Migrar_Profesores;
        EXEC [DBUGGERS].Migrar_Alumnos;
        EXEC [DBUGGERS].Migrar_Modulos;
        EXEC [DBUGGERS].Migrar_Horarios_Dias;
        EXEC [DBUGGERS].Migrar_Periodos_Curso;
        EXEC [DBUGGERS].Migrar_Cursos;
        EXEC [DBUGGERS].Migrar_Sede_Curso;
        EXEC [DBUGGERS].Migrar_Inscripciones;
        EXEC [DBUGGERS].Migrar_EvaluacionCurso;
        EXEC [DBUGGERS].Migrar_AlumnoEvaluacion;
        EXEC [DBUGGERS].Migrar_TrabajosPracticos;
        EXEC [DBUGGERS].Migrar_Final;
        EXEC [DBUGGERS].Migrar_InscripcionFinal;
        EXEC [DBUGGERS].Migrar_EvaluacionFinal;
        EXEC [DBUGGERS].Migrar_Periodos
        EXEC [DBUGGERS].Migrar_Facturas;
        EXEC [DBUGGERS].Migrar_DetalleFactura;
        EXEC [DBUGGERS].Migrar_Pagos;
        EXEC [DBUGGERS].Migrar_Encuestas;

    COMMIT TRANSACTION;
    PRINT 'Migración completada exitosamente!';
END TRY

BEGIN CATCH
    ROLLBACK TRANSACTION;
    PRINT 'Error durante la migración:';
    PRINT ERROR_MESSAGE();
END CATCH;

-- =========================
-- VERIFICACIÓN DE DATOS
-- =========================

SELECT 'Provincia' AS Tabla, COUNT(*) AS Cantidad FROM [DBUGGERS].Provincia
UNION ALL
SELECT 'Localidad', COUNT(*) FROM [DBUGGERS].Localidad
UNION ALL
SELECT 'Institucion', COUNT(*) FROM [DBUGGERS].Institucion
UNION ALL
SELECT 'Sede', COUNT(*) FROM [DBUGGERS].Sede
UNION ALL
SELECT 'Profesor', COUNT(*) FROM [DBUGGERS].Profesor
UNION ALL
SELECT 'Alumno', COUNT(*) FROM [DBUGGERS].Alumno
UNION ALL
SELECT 'Modulo', COUNT(*) FROM [DBUGGERS].Modulo
UNION ALL
SELECT 'Dia', COUNT(*) FROM [DBUGGERS].Dia
UNION ALL
SELECT 'HorarioCurso', COUNT(*) FROM [DBUGGERS].HorarioCurso
UNION ALL
SELECT 'DiaCurso', COUNT(*) FROM [DBUGGERS].DiaCurso
UNION ALL
SELECT 'PeriodoCurso', COUNT(*) FROM [DBUGGERS].PeriodoCurso
UNION ALL
SELECT 'Curso', COUNT(*) FROM [DBUGGERS].Curso
UNION ALL
SELECT 'Sede_Curso', COUNT(*) FROM [DBUGGERS].Sede_Curso
UNION ALL
SELECT 'TrabajoPractico', COUNT(*) FROM [DBUGGERS].TrabajoPractico
UNION ALL
SELECT 'Inscripcion', COUNT(*) FROM [DBUGGERS].Inscripcion
UNION ALL
SELECT 'EvaluacionCurso', COUNT(*) FROM [DBUGGERS].EvaluacionCurso
UNION ALL
SELECT 'AlumnoEvaluacion', COUNT(*) FROM [DBUGGERS].AlumnoEvaluacion
UNION ALL
SELECT 'Final', COUNT(*) FROM [DBUGGERS].Final
UNION ALL
SELECT 'InscripcionFinal', COUNT(*) FROM [DBUGGERS].InscripcionFinal
UNION ALL
SELECT 'EvaluacionFinal', COUNT(*) FROM [DBUGGERS].EvaluacionFinal
UNION ALL
SELECT 'Periodo', COUNT(*) FROM [DBUGGERS].Periodo
UNION ALL
SELECT 'Factura', COUNT(*) FROM [DBUGGERS].Factura
UNION ALL
SELECT 'DetalleFactura', COUNT(*) FROM [DBUGGERS].DetalleFactura
UNION ALL
SELECT 'Pago', COUNT(*) FROM [DBUGGERS].Pago
UNION ALL
SELECT 'Encuesta', COUNT(*) FROM [DBUGGERS].Encuesta;