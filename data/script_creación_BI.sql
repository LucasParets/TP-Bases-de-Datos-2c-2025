-- =========================
-- SCHEMA
-- =========================

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'DBUGGERS') 
    EXEC('CREATE SCHEMA DBUGGERS');
GO

---------------------------------------
---- DIMENSION TIEMPO ----
---------------------------------------

CREATE TABLE DBUGGERS.DimTiempo (
    id_Tiempo INT IDENTITY(1, 1) PRIMARY KEY,
    Anio INT NOT NULL,
    Semestre INT NOT NULL,
    Cuatrimestre INT NOT NULL,
    Mes INT NOT NULL,
    Semana INT NOT NULL
);
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_DimTiempo
AS
BEGIN

    INSERT INTO DBUGGERS.DimTiempo (Anio, Semestre, Cuatrimestre, Mes, Semana)
    SELECT DISTINCT
        YEAR(DATEADD(WEEK, v.number, p.fechaInicio)),
        CASE WHEN MONTH(DATEADD(WEEK, v.number, p.fechaInicio)) BETWEEN 1 AND 6 THEN 1 ELSE 2 END,
        CASE 
            WHEN MONTH(DATEADD(WEEK, v.number, p.fechaInicio)) BETWEEN 1 AND 4 THEN 1
            WHEN MONTH(DATEADD(WEEK, v.number, p.fechaInicio)) BETWEEN 5 AND 8 THEN 2
            ELSE 3
        END,
        MONTH(DATEADD(WEEK, v.number, p.fechaInicio)),
        DATEPART(WEEK, DATEADD(WEEK, v.number, p.fechaInicio))
    FROM DBUGGERS.Curso c
    JOIN DBUGGERS.PeriodoCurso p ON p.id_periodoCurso = c.ID_PeriodoCurso
    JOIN master..spt_values v ON v.type = 'P'
                             AND v.number BETWEEN 0 AND DATEDIFF(WEEK, p.fechaInicio, p.fechaFin)

    UNION

    SELECT DISTINCT
        YEAR(I.fecha),
        CASE WHEN MONTH(I.fecha) BETWEEN 1 AND 6 THEN 1 ELSE 2 END,
        (MONTH(I.fecha) - 1) / 4 + 1,
        MONTH(I.fecha),
        DATEPART(WEEK, I.fecha)
    FROM DBUGGERS.Inscripcion I WHERE I.fecha IS NOT NULL

    UNION

    SELECT DISTINCT
        YEAR(F.fecha),
        CASE WHEN MONTH(F.fecha) BETWEEN 1 AND 6 THEN 1 ELSE 2 END,
        (MONTH(F.fecha) - 1) / 4 + 1,
        MONTH(F.fecha),
        DATEPART(WEEK, F.fecha)
    FROM DBUGGERS.Final F WHERE F.fecha IS NOT NULL

    UNION

    SELECT DISTINCT
        YEAR(P.fecha),
        CASE WHEN MONTH(P.fecha) BETWEEN 1 AND 6 THEN 1 ELSE 2 END,
        (MONTH(P.fecha) - 1) / 4 + 1,
        MONTH(P.fecha),
        DATEPART(WEEK, P.fecha)
    FROM DBUGGERS.Pago P WHERE P.fecha IS NOT NULL

    UNION

    SELECT DISTINCT
        YEAR(Ft.fechaVencimiento),
        CASE WHEN MONTH(Ft.fechaVencimiento) BETWEEN 1 AND 6 THEN 1 ELSE 2 END,
        (MONTH(Ft.fechaVencimiento) - 1) / 4 + 1,
        MONTH(Ft.fechaVencimiento),
        DATEPART(WEEK, Ft.fechaVencimiento)
    FROM DBUGGERS.Factura Ft WHERE Ft.fechaVencimiento IS NOT NULL;

END
GO

---------------------------------------
---- DIMENSION TURNO ----
---------------------------------------

CREATE TABLE DBUGGERS.DimTurno (
    idTurno INT IDENTITY(1,1) PRIMARY KEY,
    turno VARCHAR(10) NOT NULL
);
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_DimTurno
AS
BEGIN

    INSERT INTO DBUGGERS.DimTurno (turno)
    SELECT
        turno
    FROM DBUGGERS.HorarioCurso
END
GO

---------------------------------------
---- DIMENSION SEDE ----
---------------------------------------

CREATE TABLE DBUGGERS.DimSede (
    idSede INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Ciudad VARCHAR(100),
    Direccion VARCHAR(200)
);
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_DimSede
AS
BEGIN

    INSERT INTO DBUGGERS.DimSede (Nombre, Ciudad, Direccion)
    SELECT
        s.nombre,
        COALESCE(l.nombreLocalidad, 'Desconocida'),
        COALESCE(s.direccion, 'Sin direccion')
    FROM DBUGGERS.Sede s
    LEFT JOIN DBUGGERS.Localidad l ON s.id_localidad = l.id_localidad;
END
GO

---------------------------------------
---- DIMENSION CATEGORÍA CURSO ----
---------------------------------------

CREATE TABLE DBUGGERS.DimCategoriaCurso (
    idCategoria INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_DimCategoriaCurso
AS
BEGIN

    INSERT INTO DBUGGERS.DimCategoriaCurso (Nombre)
    SELECT DISTINCT
        COALESCE(categoria, 'Sin categoría')
    FROM DBUGGERS.Curso;
END
GO

---------------------------------------
---- DIMENSION RANGO ETARIO ALUMNO ----
---------------------------------------

CREATE TABLE DBUGGERS.DimRangoEtarioAlumno (
    idRango INT IDENTITY(1,1) PRIMARY KEY,
    Desde INT NOT NULL,
    Hasta INT NOT NULL,
    Descripcion VARCHAR(50) NOT NULL
);
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_DimRangoEtarioAlumno
AS
BEGIN

    INSERT INTO DBUGGERS.DimRangoEtarioAlumno (Desde, Hasta, Descripcion)
    VALUES
        (0, 24, 'Menos de 25 años'),
        (25, 34, 'Entre 25 y 35 años'),
        (35, 49, 'Entre 35 y 50 años'),
        (50, 100, 'Más de 50 años');
END
GO

---------------------------------------
---- DIMENSION RANGO ETARIO PROFESOR ----
---------------------------------------

CREATE TABLE DBUGGERS.DimRangoEtarioProfesor (
    idRango INT IDENTITY(1,1) PRIMARY KEY,
    Desde INT NOT NULL,
    Hasta INT NOT NULL,
    Descripcion VARCHAR(50) NOT NULL
);
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_DimRangoEtarioProfesor
AS
BEGIN

    INSERT INTO DBUGGERS.DimRangoEtarioProfesor (Desde, Hasta, Descripcion)
    VALUES
        (25, 34, 'Entre 25 y 35 años'),
        (35, 49, 'Entre 35 y 50 años'),
        (50, 100, 'Más de 50 años');
END
GO

---------------------------------------
---- DIMENSION MEDIO PAGO ----
---------------------------------------

CREATE TABLE DBUGGERS.DimMedioPago (
    idMedioPago INT IDENTITY(1,1) PRIMARY KEY,
    Descripcion VARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_DimMedioPago
AS
BEGIN

    INSERT INTO DBUGGERS.DimMedioPago (Descripcion)
    SELECT DISTINCT
        medioPago
    FROM DBUGGERS.Pago
    WHERE medioPago IS NOT NULL;
END
GO

---------------------------------------
---- DIMENSION BLOQUE SATISFACCION ----
---------------------------------------

CREATE TABLE DBUGGERS.DimBloqueSatisfaccion (
    idBloque INT IDENTITY(1,1) PRIMARY KEY,
    Desde INT NOT NULL,
    Hasta INT NOT NULL,
    Descripcion VARCHAR(50) NOT NULL
); 
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_DimBloqueSatisfaccion
AS
BEGIN

    INSERT INTO DBUGGERS.DimBloqueSatisfaccion (Desde, Hasta, Descripcion)
    VALUES
        (1, 4, 'INSATISFECHOS'),
        (5, 6, 'NEUTRALES'),
        (7, 10, 'SATISFECHOS');
END
GO


-- =========================
-- TABLAS DE HECHOS
-- =========================

---------------------------------------
---- INSCRIPCION ----
---------------------------------------

CREATE TABLE DBUGGERS.HechoInscripcion (
    idTiempo INT NOT NULL,
    idSede INT NOT NULL,
    idCategoria INT NOT NULL,
    idTurno INT NOT NULL,

    Inscripciones INT NOT NULL,
    Confirmadas INT NOT NULL,

    FOREIGN KEY (idTiempo) REFERENCES DBUGGERS.DimTiempo(id_Tiempo),
    FOREIGN KEY (idSede) REFERENCES DBUGGERS.DimSede(idSede),
    FOREIGN KEY (idCategoria) REFERENCES DBUGGERS.DimCategoriaCurso(idCategoria),
    FOREIGN KEY (idTurno) REFERENCES DBUGGERS.DimTurno(idTurno)
);
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_HechoInscripcion
AS
BEGIN

    INSERT INTO DBUGGERS.HechoInscripcion (
        idTiempo, idSede, idCategoria, idTurno,
        Inscripciones, Confirmadas
    )
    SELECT  
        dti.id_Tiempo,
        ds.idSede,
        dc.idCategoria,
        dtr.idTurno,
        COUNT(*) AS inscripciones,
        SUM(CASE WHEN i.estado = 'Confirmada' THEN 1 ELSE 0 END) AS confirmadas
    FROM DBUGGERS.Inscripcion i
    JOIN DBUGGERS.Curso c ON c.ID_Curso = i.ID_Curso
    JOIN DBUGGERS.Sede_Curso sc ON c.id_curso = sc.id_curso
    JOIN DBUGGERS.Sede s ON sc.id_sede = s.id_sede
    JOIN DBUGGERS.Alumno a ON i.id_alumno = a.id_alumno
    JOIN DBUGGERS.HorarioCurso h ON c.id_horarioCurso = h.id_horarioCurso
    JOIN DBUGGERS.DimTiempo dti
        ON dti.Anio = YEAR(i.fecha)
        AND dti.Mes = MONTH(i.fecha)
    JOIN DBUGGERS.DimSede ds
        ON ds.nombre = s.nombre
    JOIN DBUGGERS.DimTurno dtr
        ON dtr.turno = h.turno
    JOIN DBUGGERS.DimCategoriaCurso dc
        ON dc.Nombre = COALESCE(c.categoria, 'Sin categoría')
    JOIN DBUGGERS.DimRangoEtarioAlumno dr
        ON FLOOR(DATEDIFF(DAY, a.fechaNacimiento, i.fecha) / 365.25) BETWEEN dr.Desde AND dr.Hasta
    GROUP BY 
        dti.id_Tiempo,
        ds.idSede,
        dc.idCategoria,
        dtr.idTurno;
END
GO

---------------------------------------
---- CURSADA ----
---------------------------------------


CREATE TABLE DBUGGERS.HechoCursada (
    idTiempoInicio INT NOT NULL,
    idSede INT NOT NULL,
    idCategoria INT NOT NULL,

    Cursantes INT NOT NULL,
    Aprobados INT NOT NULL,
    DuracionDias INT NOT NULL,

    FOREIGN KEY (idTiempoInicio) REFERENCES DBUGGERS.DimTiempo(id_Tiempo),
    FOREIGN KEY (idSede) REFERENCES DBUGGERS.DimSede(idSede),
    FOREIGN KEY (idCategoria) REFERENCES DBUGGERS.DimCategoriaCurso(idCategoria)
);
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_HechoCursada
AS
BEGIN
    SET NOCOUNT ON;
    
    TRUNCATE TABLE DBUGGERS.HechoCursada;
    
    WITH CTE_AlumnosPorCurso AS (
        SELECT DISTINCT
            c.id_curso,
            aev.id_alumno
        FROM DBUGGERS.Curso c
        INNER JOIN DBUGGERS.EvaluacionCurso e ON c.id_curso = e.id_curso
        INNER JOIN DBUGGERS.AlumnoEvaluacion aev ON e.id_evaluacion = aev.id_evaluacion
        WHERE aev.nota IS NOT NULL
    ),
    CTE_AprobadosModulos AS (
        SELECT 
            e.id_curso,
            aev.id_alumno,
            CASE 
                WHEN MIN(CASE WHEN aev.nota >= 4 THEN 1 ELSE 0 END) = 1 
                THEN 1 
                ELSE 0 
            END AS AproboModulos
        FROM DBUGGERS.EvaluacionCurso e
        INNER JOIN DBUGGERS.AlumnoEvaluacion aev ON e.id_evaluacion = aev.id_evaluacion
        WHERE aev.nota IS NOT NULL
        GROUP BY e.id_curso, aev.id_alumno
    ),
    CTE_AprobadosTP AS (
        SELECT DISTINCT
            tp.id_curso,
            tp.id_alumno,
            CASE WHEN tp.nota >= 4 THEN 1 ELSE 0 END AS AproboTP
        FROM DBUGGERS.TrabajoPractico tp
        WHERE tp.nota IS NOT NULL
    ),
    CTE_AprobacionCompleta AS (
        SELECT 
            ac.id_curso,
            ac.id_alumno,
            am.AproboModulos,
            COALESCE(atp.AproboTP, 1) AS AproboTP 
        FROM CTE_AlumnosPorCurso ac
        LEFT JOIN CTE_AprobadosModulos am ON ac.id_curso = am.id_curso AND ac.id_alumno = am.id_alumno
        LEFT JOIN CTE_AprobadosTP atp ON ac.id_curso = atp.id_curso AND ac.id_alumno = atp.id_alumno
    ),
    CTE_ResumenPorCurso AS (
        SELECT 
            c.id_curso,
            YEAR(p.fechaInicio) AS AnioInicio,
            MONTH(p.fechaInicio) AS MesInicio,
            s.nombre AS SedeNombre,
            COALESCE(c.categoria, 'Sin categoría') AS CategoriaNombre,
            COUNT(DISTINCT ac.id_alumno) AS Cursantes,
            SUM(CASE 
                WHEN ac.AproboModulos = 1 AND ac.AproboTP = 1 
                THEN 1 
                ELSE 0 
            END) AS Aprobados,
            DATEDIFF(DAY, p.fechaInicio, p.fechaFin) AS DuracionDias
        FROM DBUGGERS.Curso c
        INNER JOIN DBUGGERS.Sede_Curso sc ON c.id_curso = sc.id_curso
        INNER JOIN DBUGGERS.Sede s ON sc.id_sede = s.id_sede
        INNER JOIN DBUGGERS.PeriodoCurso p ON c.id_periodoCurso = p.id_periodoCurso
        INNER JOIN CTE_AprobacionCompleta ac ON c.id_curso = ac.id_curso
        WHERE p.fechaInicio IS NOT NULL AND p.fechaFin IS NOT NULL
        GROUP BY 
            c.id_curso,
            YEAR(p.fechaInicio),
            MONTH(p.fechaInicio),
            s.nombre,
            COALESCE(c.categoria, 'Sin categoría'),
            p.fechaInicio,
            p.fechaFin
    ),
    CTE_AgrupadoFinal AS (
        SELECT 
            rpc.AnioInicio,
            rpc.MesInicio,
            rpc.SedeNombre,
            rpc.CategoriaNombre,
            SUM(rpc.Cursantes) AS TotalCursantes,
            SUM(rpc.Aprobados) AS TotalAprobados,
            AVG(rpc.DuracionDias) AS DuracionPromedio
        FROM CTE_ResumenPorCurso rpc
        WHERE rpc.Cursantes > 0
        GROUP BY 
            rpc.AnioInicio,
            rpc.MesInicio,
            rpc.SedeNombre,
            rpc.CategoriaNombre
    )
    INSERT INTO DBUGGERS.HechoCursada (
        idTiempoInicio, idSede, idCategoria,
        Cursantes, Aprobados, DuracionDias
    )
    SELECT
        dti.id_Tiempo,
        ds.idSede,
        dc.idCategoria,
        af.TotalCursantes,
        af.TotalAprobados,
        ROUND(af.DuracionPromedio, 0) AS DuracionDias
    FROM CTE_AgrupadoFinal af
    INNER JOIN DBUGGERS.DimTiempo dti 
        ON dti.Anio = af.AnioInicio
        AND dti.Mes = af.MesInicio
        AND dti.Semestre = CASE WHEN af.MesInicio BETWEEN 1 AND 6 THEN 1 ELSE 2 END
        AND dti.Cuatrimestre = CASE 
                                  WHEN af.MesInicio BETWEEN 1 AND 4 THEN 1
                                  WHEN af.MesInicio BETWEEN 5 AND 8 THEN 2
                                  ELSE 3 
                               END
        AND dti.Semana = DATEPART(WEEK, DATEFROMPARTS(af.AnioInicio, af.MesInicio, 1))
    INNER JOIN DBUGGERS.DimSede ds ON ds.nombre = af.SedeNombre
    INNER JOIN DBUGGERS.DimCategoriaCurso dc ON dc.Nombre = af.CategoriaNombre;
    

    DECLARE @TotalReg INT = @@ROWCOUNT;
    DECLARE @TotalCurs INT = ISNULL((SELECT SUM(Cursantes) FROM DBUGGERS.HechoCursada), 0);
    DECLARE @TotalApr INT = ISNULL((SELECT SUM(Aprobados) FROM DBUGGERS.HechoCursada), 0);
    
    -- Verificar consistencia
    IF EXISTS (SELECT 1 FROM DBUGGERS.HechoCursada WHERE Aprobados > Cursantes)
    BEGIN
        
        SELECT TOP 5
            s.Nombre AS Sede,
            ti.Anio,
            hc.Cursantes,
            hc.Aprobados,
            CAST(hc.Aprobados * 100.0 / NULLIF(hc.Cursantes, 0) AS DECIMAL(5,2)) AS Porcentaje
        FROM DBUGGERS.HechoCursada hc
        JOIN DBUGGERS.DimSede s ON hc.idSede = s.idSede
        JOIN DBUGGERS.DimTiempo ti ON hc.idTiempoInicio = ti.id_Tiempo
        WHERE hc.Aprobados > hc.Cursantes;
    END
    
    -- Si no hay datos, insertar mínimo
    IF @TotalReg = 0
    BEGIN
        
        INSERT INTO DBUGGERS.HechoCursada (
            idTiempoInicio, idSede, idCategoria,
            Cursantes, Aprobados, DuracionDias
        )
        SELECT TOP 1
            dti.id_Tiempo,
            ds.idSede,
            dc.idCategoria,
            0, 0, 30
        FROM DBUGGERS.Curso c
        INNER JOIN DBUGGERS.Sede_Curso sc ON c.id_curso = sc.id_curso
        INNER JOIN DBUGGERS.Sede s ON sc.id_sede = s.id_sede
        INNER JOIN DBUGGERS.PeriodoCurso p ON c.id_periodoCurso = p.id_periodoCurso
        INNER JOIN DBUGGERS.DimCategoriaCurso dc ON dc.Nombre = COALESCE(c.categoria, 'Sin categoría')
        INNER JOIN DBUGGERS.DimSede ds ON ds.nombre = s.nombre
        INNER JOIN DBUGGERS.DimTiempo dti 
            ON dti.Anio = YEAR(p.fechaInicio) 
            AND dti.Mes = MONTH(p.fechaInicio)
            AND dti.Semestre = CASE WHEN MONTH(p.fechaInicio) BETWEEN 1 AND 6 THEN 1 ELSE 2 END
            AND dti.Cuatrimestre = CASE 
                                      WHEN MONTH(p.fechaInicio) BETWEEN 1 AND 4 THEN 1
                                      WHEN MONTH(p.fechaInicio) BETWEEN 5 AND 8 THEN 2
                                      ELSE 3 
                                   END
            AND dti.Semana = DATEPART(WEEK, p.fechaInicio)
        WHERE p.fechaInicio IS NOT NULL;
    END
END
GO





---------------------------------------
---- FINALES ----
---------------------------------------


CREATE TABLE DBUGGERS.HechoFinal (
    idTiempo INT NOT NULL,
    idSede INT NOT NULL,
    idCategoria INT NOT NULL,
    idRangoAlumno INT NOT NULL,

    NotaPromedio DECIMAL(5,2),
    Presentes INT,
    Ausentes INT,
    MesesPromedioFinalizacion DECIMAL(5,2),

    FOREIGN KEY (idTiempo) REFERENCES DBUGGERS.DimTiempo(id_Tiempo),
    FOREIGN KEY (idSede) REFERENCES DBUGGERS.DimSede(idSede),
    FOREIGN KEY (idCategoria) REFERENCES DBUGGERS.DimCategoriaCurso(idCategoria),
    FOREIGN KEY (idRangoAlumno) REFERENCES DBUGGERS.DimRangoEtarioAlumno(idRango)
);
GO


CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_HechoFinal
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Datos base de finales
    WITH CTE_FinalBase AS (
        SELECT DISTINCT
            f.id_final,
            f.fecha,
            f.id_curso,
            s.id_sede,
            s.nombre AS sede_nombre,
            c.categoria,
            pc.fechaInicio
        FROM DBUGGERS.Final f
        INNER JOIN DBUGGERS.Curso c ON f.ID_Curso = c.ID_Curso
        INNER JOIN DBUGGERS.PeriodoCurso pc ON c.id_periodoCurso = pc.id_periodoCurso
        INNER JOIN DBUGGERS.Sede_Curso sc ON c.id_curso = sc.id_curso
        INNER JOIN DBUGGERS.Sede s ON sc.ID_Sede = s.ID_Sede
        WHERE f.fecha IS NOT NULL
          AND pc.fechaInicio IS NOT NULL
          AND pc.fechaInicio <= f.fecha
    ),
    -- Datos de alumnos por final - TODOS LOS ALUMNOS
    CTE_AlumnosFinal AS (
        SELECT
            ef.id_final,
            ef.id_alumno,
            a.fechaNacimiento,
            MAX(CASE WHEN ef.presente = 1 THEN 1 ELSE 0 END) AS presente,
            AVG(CASE 
                WHEN ef.presente = 1 AND ef.nota IS NOT NULL 
                THEN CAST(ef.nota AS DECIMAL(5,2)) 
                ELSE NULL 
            END) AS nota_promedio,
            -- Flag para saber si aprobó
            MAX(CASE 
                WHEN ef.presente = 1 AND ef.nota >= 4 
                THEN 1 
                ELSE 0 
            END) AS aprobo
        FROM DBUGGERS.EvaluacionFinal ef
        INNER JOIN DBUGGERS.Alumno a ON ef.id_alumno = a.id_alumno
        GROUP BY ef.id_final, ef.id_alumno, a.fechaNacimiento
    ),
    -- Agrupar datos para cálculo
    CTE_Agrupado AS (
        SELECT
            fb.fecha,
            fb.sede_nombre,
            fb.categoria,
            fb.fechaInicio,
            af.presente,
            af.nota_promedio,
            af.fechaNacimiento,
            af.aprobo,
            DATEDIFF(YEAR, af.fechaNacimiento, fb.fecha) -
                CASE 
                    WHEN DATEADD(YEAR, DATEDIFF(YEAR, af.fechaNacimiento, fb.fecha), af.fechaNacimiento) > fb.fecha
                    THEN 1 
                    ELSE 0 
                END AS edad
        FROM CTE_FinalBase fb
        INNER JOIN CTE_AlumnosFinal af ON fb.id_final = af.id_final
    ),
    -- Calcular meses promedio solo para aprobados por grupo
    CTE_MesesAprobados AS (
        SELECT
            dt_final.id_Tiempo,
            ds.idSede,
            dc.idCategoria,
            dra.idRango,
            -- Promedio de meses solo PARA APROBADOS
            ROUND(AVG(CAST(DATEDIFF(MONTH, ag.fechaInicio, ag.fecha) AS DECIMAL(5,2))), 2) AS MesesPromedioAprobados
        FROM CTE_Agrupado ag
        INNER JOIN DBUGGERS.DimTiempo dt_final 
            ON dt_final.Anio = YEAR(ag.fecha) 
            AND dt_final.Mes = MONTH(ag.fecha)
            AND dt_final.Semestre = CASE WHEN MONTH(ag.fecha) BETWEEN 1 AND 6 THEN 1 ELSE 2 END
            AND dt_final.Cuatrimestre = CASE 
                WHEN MONTH(ag.fecha) BETWEEN 1 AND 4 THEN 1
                WHEN MONTH(ag.fecha) BETWEEN 5 AND 8 THEN 2
                ELSE 3 
            END
            AND dt_final.Semana = DATEPART(WEEK, ag.fecha)
        INNER JOIN DBUGGERS.DimSede ds ON ds.Nombre = ag.sede_nombre
        INNER JOIN DBUGGERS.DimCategoriaCurso dc ON dc.Nombre = COALESCE(ag.categoria, 'Sin categoría')
        INNER JOIN DBUGGERS.DimRangoEtarioAlumno dra ON ag.edad BETWEEN dra.Desde AND dra.Hasta
        WHERE ag.aprobo = 1  
        GROUP BY
            dt_final.id_Tiempo,
            ds.idSede,
            dc.idCategoria,
            dra.idRango
    )
    -- Insertar en tabla de hechos
    INSERT INTO DBUGGERS.HechoFinal (
        idTiempo, idSede, idCategoria, idRangoAlumno,
        NotaPromedio, Presentes, Ausentes,
        MesesPromedioFinalizacion
    )
    SELECT
        dt_final.id_Tiempo,
        ds.idSede,
        dc.idCategoria,
        dra.idRango,
        
        -- Nota promedio de TODOS los presentes
        ROUND(AVG(CASE 
            WHEN ag.presente = 1 AND ag.nota_promedio IS NOT NULL 
            THEN ag.nota_promedio 
            ELSE NULL 
        END), 2) AS NotaPromedio,
        
        -- Contar TODOS los presentes
        SUM(ag.presente) AS Presentes,
        
        -- Contar TODOS los ausentes
        SUM(CASE WHEN ag.presente = 0 THEN 1 ELSE 0 END) AS Ausentes,
        
        -- Meses promedio SOLO DE APROBADOS 
        COALESCE(ma.MesesPromedioAprobados, 0) AS MesesPromedioFinalizacion
        
    FROM CTE_Agrupado ag
    INNER JOIN DBUGGERS.DimTiempo dt_final 
        ON dt_final.Anio = YEAR(ag.fecha) 
        AND dt_final.Mes = MONTH(ag.fecha)
        AND dt_final.Semestre = CASE WHEN MONTH(ag.fecha) BETWEEN 1 AND 6 THEN 1 ELSE 2 END
        AND dt_final.Cuatrimestre = CASE 
            WHEN MONTH(ag.fecha) BETWEEN 1 AND 4 THEN 1
            WHEN MONTH(ag.fecha) BETWEEN 5 AND 8 THEN 2
            ELSE 3 
        END
        AND dt_final.Semana = DATEPART(WEEK, ag.fecha)
        
    INNER JOIN DBUGGERS.DimSede ds ON ds.Nombre = ag.sede_nombre
    INNER JOIN DBUGGERS.DimCategoriaCurso dc ON dc.Nombre = COALESCE(ag.categoria, 'Sin categoría')
    INNER JOIN DBUGGERS.DimRangoEtarioAlumno dra ON ag.edad BETWEEN dra.Desde AND dra.Hasta
        
    LEFT JOIN CTE_MesesAprobados ma 
        ON dt_final.id_Tiempo = ma.id_Tiempo
        AND ds.idSede = ma.idSede
        AND dc.idCategoria = ma.idCategoria
        AND dra.idRango = ma.idRango  
        
    GROUP BY
        dt_final.id_Tiempo,
        ds.idSede,
        dc.idCategoria,
        dra.idRango,
        ma.MesesPromedioAprobados;
END
GO


---------------------------------------
---- PAGO ----
---------------------------------------


CREATE TABLE DBUGGERS.HechoPago (
    idTiempo INT NOT NULL,
    idSede INT NOT NULL,
    idCategoria INT NOT NULL,
    idMedioPago INT NULL,

    MontoPagado DECIMAL(10,2) NOT NULL,
    MontoEsperado DECIMAL(10,2) NOT NULL,
    PagosEnFecha INT NOT NULL,
    PagosAtrasados INT NOT NULL,
    PagosNoHechos INT NOT NULL,

    FOREIGN KEY (idTiempo) REFERENCES DBUGGERS.DimTiempo(id_Tiempo),
    FOREIGN KEY (idSede) REFERENCES DBUGGERS.DimSede(idSede),
    FOREIGN KEY (idCategoria) REFERENCES DBUGGERS.DimCategoriaCurso(idCategoria),
    FOREIGN KEY (idMedioPago) REFERENCES DBUGGERS.DimMedioPago(idMedioPago)
);
GO

IF NOT EXISTS (
    SELECT 1 FROM DBUGGERS.DimMedioPago WHERE Descripcion = 'Sin pago'
)
BEGIN
    INSERT INTO DBUGGERS.DimMedioPago (Descripcion)
    VALUES ('Sin pago');
END
GO


CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_HechoPago
AS
BEGIN
    DECLARE @idMedioPagoSinPago INT;
    SELECT @idMedioPagoSinPago = idMedioPago 
    FROM DBUGGERS.DimMedioPago 
    WHERE Descripcion = 'Sin pago';
    
    INSERT INTO DBUGGERS.HechoPago (
        idTiempo, idSede, idCategoria, idMedioPago,
        MontoPagado, MontoEsperado, PagosEnFecha, PagosAtrasados, PagosNoHechos
    )
    SELECT  
        dt.id_Tiempo,
        ds.idSede,
        dc.idCategoria,
        ISNULL(dm.idMedioPago, @idMedioPagoSinPago) AS idMedioPago,
        
        -- MONTO PAGADO: Distribuir proporcionalmente por curso
        SUM(CASE 
            WHEN p.id_pago IS NOT NULL 
            THEN p.importe * (df.importe / NULLIF(f.importeTotal, 0))
            ELSE 0 
        END) AS pagado,
        
        -- MONTO ESPERADO: Importe específico de ESTE curso
        SUM(df.importe) AS esperado,
        
        -- PAGOS EN FECHA: Contar si el pago de la factura fue en fecha
        SUM(CASE 
            WHEN p.id_pago IS NOT NULL 
                 AND p.fecha <= f.fechaVencimiento 
            THEN 1 
            ELSE 0 
        END) AS enFecha,
        
        -- PAGOS ATRASADOS: Contar si el pago de la factura fue atrasado
        SUM(CASE 
            WHEN p.id_pago IS NOT NULL 
                 AND p.fecha > f.fechaVencimiento 
            THEN 1 
            ELSE 0 
        END) AS atrasados,
        
        -- PAGOS NO HECHOS: Contar si la factura NO tiene pago
        SUM(CASE 
            WHEN p.id_pago IS NULL 
            THEN 1 
            ELSE 0 
        END) AS noHechos
        
    FROM DBUGGERS.Factura f
    LEFT JOIN DBUGGERS.Pago p 
        ON f.id_factura = p.id_factura
    JOIN DBUGGERS.DetalleFactura df 
        ON f.id_factura = df.id_factura
    JOIN DBUGGERS.Curso c 
        ON df.id_curso = c.id_curso
    JOIN DBUGGERS.Sede_Curso sc 
        ON c.id_curso = sc.id_curso
    JOIN DBUGGERS.Sede s 
        ON sc.id_sede = s.id_sede
    LEFT JOIN DBUGGERS.DimMedioPago dm
        ON dm.Descripcion = p.medioPago
    JOIN DBUGGERS.DimTiempo dt
        ON dt.Anio = YEAR(ISNULL(p.fecha, f.fechaVencimiento))
        AND dt.Mes = MONTH(ISNULL(p.fecha, f.fechaVencimiento))
    JOIN DBUGGERS.DimSede ds
        ON ds.Nombre = s.nombre
    JOIN DBUGGERS.DimCategoriaCurso dc
        ON dc.Nombre = COALESCE(c.categoria, 'Sin categoría')
    
    GROUP BY
        dt.id_Tiempo,
        ds.idSede,
        dc.idCategoria,
        ISNULL(dm.idMedioPago, @idMedioPagoSinPago);
END
GO





---------------------------------------
---- ENCUESTAS ----
---------------------------------------

CREATE TABLE DBUGGERS.HechoEncuesta (
    idTiempo INT NOT NULL,
    idSede INT NOT NULL,
    idRangoProfesor INT NOT NULL,
    idBloqueSatisfaccion INT NOT NULL,

    Cantidad INT NOT NULL,

    FOREIGN KEY (idTiempo) REFERENCES DBUGGERS.DimTiempo(id_Tiempo),
    FOREIGN KEY (idSede) REFERENCES DBUGGERS.DimSede(idSede),
    FOREIGN KEY (idRangoProfesor) REFERENCES DBUGGERS.DimRangoEtarioProfesor(idRango),
    FOREIGN KEY (idBloqueSatisfaccion) REFERENCES DBUGGERS.DimBloqueSatisfaccion(idBloque)
);
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_HechoEncuesta
AS
BEGIN
    SET NOCOUNT ON;
    
    
    -- Insertar contando encuestas agrupadas por dimensiones
    INSERT INTO DBUGGERS.HechoEncuesta (
        idTiempo, idSede, idRangoProfesor, idBloqueSatisfaccion, Cantidad
    )
    SELECT  
        dt.id_Tiempo,
        ds.idSede,
        dr.idRango,
        db.idBloque,
        COUNT(*) AS Cantidad
    FROM DBUGGERS.Encuesta e
    INNER JOIN DBUGGERS.Curso c ON c.ID_Curso = e.ID_Curso
    INNER JOIN DBUGGERS.Sede_Curso sc ON sc.id_curso = c.ID_Curso
    INNER JOIN DBUGGERS.Sede s ON s.id_sede = sc.id_sede
    LEFT JOIN DBUGGERS.Profesor p ON p.id_profesor = c.id_profesor
    
    -- Calcula el promedio de las 4 notas en el JOIN mismo
    CROSS APPLY (
        SELECT ROUND(AVG(CAST(nota_valor AS DECIMAL(5,2))), 2) AS promedio
        FROM (VALUES 
            (e.nota1), 
            (e.nota2), 
            (e.nota3), 
            (e.nota4)
        ) AS notas(nota_valor)
        WHERE nota_valor IS NOT NULL
    ) AS calc_promedio
    
    INNER JOIN DBUGGERS.DimRangoEtarioProfesor dr
        ON FLOOR(DATEDIFF(DAY,
                          COALESCE(p.fechaNacimiento, '1980-01-01'),
                          e.fechaRegistro
                         ) / 365.25)
           BETWEEN dr.Desde AND dr.Hasta
    INNER JOIN DBUGGERS.DimSede ds ON ds.Nombre = s.nombre
    INNER JOIN DBUGGERS.DimBloqueSatisfaccion db
        ON calc_promedio.promedio BETWEEN db.Desde AND db.Hasta
    INNER JOIN DBUGGERS.DimTiempo dt
        ON dt.Anio = YEAR(e.fechaRegistro) 
        AND dt.Mes = MONTH(e.fechaRegistro)
    WHERE e.fechaRegistro IS NOT NULL
      AND (e.nota1 IS NOT NULL OR e.nota2 IS NOT NULL 
           OR e.nota3 IS NOT NULL OR e.nota4 IS NOT NULL)
    GROUP BY dt.id_Tiempo, ds.idSede, dr.idRango, db.idBloque;
END
GO



-- =========================
-- CARGA DE DIMENSIONES Y HECHOS
-- =========================

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_Dimensiones
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

            EXEC DBUGGERS.Migrar_DimTiempo;
            EXEC DBUGGERS.Migrar_DimTurno;
            EXEC DBUGGERS.Migrar_DimSede;
            EXEC DBUGGERS.Migrar_DimCategoriaCurso;
            EXEC DBUGGERS.Migrar_DimRangoEtarioAlumno;
            EXEC DBUGGERS.Migrar_DimRangoEtarioProfesor;
            EXEC DBUGGERS.Migrar_DimMedioPago;
            EXEC DBUGGERS.Migrar_DimBloqueSatisfaccion;

            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_Hechos
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

            EXEC DBUGGERS.Migrar_HechoInscripcion;
            EXEC DBUGGERS.Migrar_HechoPago;
            EXEC DBUGGERS.Migrar_HechoCursada;
            EXEC DBUGGERS.Migrar_HechoFinal;
            EXEC DBUGGERS.Migrar_HechoEncuesta;

            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE DBUGGERS.Migrar_Todo
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        EXEC DBUGGERS.Migrar_Dimensiones;

        EXEC DBUGGERS.Migrar_Hechos;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO
EXEC DBUGGERS.Migrar_Todo;
GO


--VISTAS--

--1.
CREATE OR ALTER VIEW DBUGGERS.vw_CategoriasTurnosMasSolicitados AS
SELECT
    Anio,
    Sede,
    Categoria,
    Turno,
    CantInscriptos
FROM (
        SELECT
            cat.Nombre AS Categoria,
            t.Turno,
            s.Nombre AS Sede,
            ti.Anio,
            SUM(hi.Inscripciones) AS CantInscriptos,
            ROW_NUMBER() OVER (
                PARTITION BY s.Nombre, ti.Anio
                ORDER BY SUM(hi.Inscripciones) DESC
            ) AS rn
        FROM DBUGGERS.HechoInscripcion hi
        JOIN DBUGGERS.DimCategoriaCurso cat ON hi.idCategoria = cat.idCategoria
        JOIN DBUGGERS.DimTurno t ON hi.idTurno = t.idTurno
        JOIN DBUGGERS.DimSede s ON hi.idSede = s.idSede
        JOIN DBUGGERS.DimTiempo ti ON hi.idTiempo = ti.id_Tiempo
        GROUP BY cat.Nombre, t.Turno, s.Nombre, ti.Anio
    ) AS rankeado
WHERE rankeado.rn <= 3;
GO

--2.
CREATE VIEW DBUGGERS.vw_TasaRechazoInscripciones AS
SELECT
    s.Nombre AS Sede,
    ti.Mes,
    ti.Anio,
    SUM(hi.Inscripciones) AS InscripcionesTotales,
    SUM(hi.Inscripciones - hi.Confirmadas) AS Rechazadas,
    CAST(
    SUM(CAST(hi.Inscripciones - hi.Confirmadas AS DECIMAL(10,2))) * 100.0 / 
    NULLIF(SUM(hi.Inscripciones), 0) AS DECIMAL(5,2)
) AS PorcentajeRechazo
FROM DBUGGERS.HechoInscripcion hi
JOIN DBUGGERS.DimSede s ON hi.idSede = s.idSede
JOIN DBUGGERS.DimTiempo ti ON hi.idTiempo = ti.id_Tiempo
GROUP BY s.Nombre, ti.anio, ti.mes;
GO

--3.
CREATE VIEW DBUGGERS.vw_DesempenoCursada AS
SELECT 
    s.Nombre AS Sede,
    ti.Anio,
    SUM(hc.Cursantes) AS CursantesTotales,
    SUM(hc.Aprobados) AS AprobadosTotales,
    CAST(SUM(hc.Aprobados) * 100.0 /
         SUM(hc.Cursantes) AS DECIMAL(5,2)) AS PorcentajeAprobacion
FROM DBUGGERS.HechoCursada hc
JOIN DBUGGERS.DimSede s ON hc.idSede = s.idSede
JOIN DBUGGERS.DimTiempo ti ON hc.idTiempoInicio = ti.id_Tiempo
GROUP BY s.Nombre, ti.Anio;
GO

--4.
CREATE OR ALTER VIEW DBUGGERS.vw_TiempoFinalizacionPorCategoriaAnio
AS
SELECT
    dc.Nombre AS categoria,
    dt.Anio AS anio_inicio_curso,  
    ROUND(AVG(hf.MesesPromedioFinalizacion), 2) AS tiempo_promedio_meses,
    SUM(hf.Presentes) AS cantidad_alumnos_aprobados
FROM DBUGGERS.HechoFinal hf
INNER JOIN DBUGGERS.DimTiempo dt ON hf.idTiempo = dt.id_Tiempo
INNER JOIN DBUGGERS.DimCategoriaCurso dc ON hf.idCategoria = dc.idCategoria
WHERE hf.MesesPromedioFinalizacion IS NOT NULL  
GROUP BY dc.Nombre, dt.Anio;
GO

--5.
CREATE VIEW DBUGGERS.vw_NotaPromedioFinales AS
SELECT
    cc.Nombre AS Categoria,
    ti.Anio,
    ti.Semestre,
    re.Descripcion AS RangoEtario,
    ROUND(
        CASE 
            WHEN SUM(f.Presentes) > 0 
            THEN SUM(f.NotaPromedio * f.Presentes) / SUM(f.Presentes)
            ELSE 0 
        END,
        2
    ) AS NotaPromedio,
    SUM(f.Presentes) AS TotalAlumnosPresentes,
    COUNT(*) AS CantidadFinalesAnalizados
FROM DBUGGERS.HechoFinal f
JOIN DBUGGERS.DimRangoEtarioAlumno re ON f.idRangoAlumno = re.idRango
JOIN DBUGGERS.DimTiempo ti ON f.idTiempo = ti.id_Tiempo
JOIN DBUGGERS.DimCategoriaCurso cc ON f.idCategoria = cc.idCategoria
WHERE f.Presentes > 0 
GROUP BY cc.Nombre, re.Descripcion, ti.Semestre, ti.Anio;
GO

--6. 
CREATE VIEW DBUGGERS.vw_TasaAusentismoFinal AS
SELECT 
    s.Nombre AS Sede,
    ti.Anio,
    ti.Semestre,
    SUM(f.Ausentes + f.Presentes) AS Inscriptos,
    CAST(SUM(f.Ausentes) * 100.0 /
         SUM(f.Ausentes + f.Presentes) AS DECIMAL(5,2)) AS Ausentismo
FROM DBUGGERS.HechoFinal f
JOIN DBUGGERS.DimTiempo ti ON f.idTiempo = ti.id_Tiempo
JOIN DBUGGERS.DimSede s ON f.idSede = s.idSede
GROUP BY s.Nombre, ti.Anio, ti.Semestre
GO

-- 7. 
CREATE OR ALTER VIEW DBUGGERS.vw_DesvioPagos AS
SELECT
    dt.Anio,
    CASE 
        WHEN dt.Mes BETWEEN 1 AND 6 THEN 1 
        ELSE 2 
    END AS Semestre,
    ds.Nombre AS Sede,
    
    SUM(hp.PagosEnFecha + hp.PagosAtrasados) AS TotalPagosRealizados,
    
    SUM(hp.PagosAtrasados) AS PagosFueraTermino,
    
    ROUND(
        CAST(SUM(hp.PagosAtrasados) AS FLOAT) * 100.0 / 
        NULLIF(SUM(hp.PagosEnFecha + hp.PagosAtrasados), 0), 
        2
    ) AS PorcentajeDesvio,
    
    -- Datos adicionales para contexto
    SUM(hp.PagosEnFecha) AS PagosEnFecha,
    SUM(hp.PagosNoHechos) AS FacturasSinPago,
    SUM(hp.MontoPagado) AS MontoTotalPagado,
    SUM(hp.MontoEsperado) AS MontoTotalEsperado

FROM DBUGGERS.HechoPago hp
JOIN DBUGGERS.DimTiempo dt ON hp.idTiempo = dt.id_Tiempo
JOIN DBUGGERS.DimSede ds ON hp.idSede = ds.idSede


WHERE hp.idMedioPago != (SELECT idMedioPago FROM DBUGGERS.DimMedioPago WHERE Descripcion = 'Sin pago')
  AND (hp.PagosEnFecha + hp.PagosAtrasados) > 0  

GROUP BY dt.Anio, 
         CASE WHEN dt.Mes BETWEEN 1 AND 6 THEN 1 ELSE 2 END,
         ds.Nombre;
GO

-- 8. 
CREATE VIEW DBUGGERS.vw_TasaMorosidadMensual AS
SELECT
    dt.Anio,
    dt.Mes,
    ds.Nombre AS Sede,
    SUM(hp.MontoEsperado) AS FacturacionEsperada,
    SUM(CASE WHEN dm.Descripcion = 'Sin pago' THEN hp.MontoEsperado ELSE 0 END) AS MontoAdeudado,
    ROUND(
        CAST(
            SUM(CASE WHEN dm.Descripcion = 'Sin pago' THEN hp.MontoEsperado ELSE 0 END) 
            AS FLOAT
        ) 
        / NULLIF(SUM(hp.MontoEsperado), 0) * 100,
        2
    ) AS TasaMorosidadPorcentaje
FROM DBUGGERS.HechoPago hp
JOIN DBUGGERS.DimTiempo dt ON hp.idTiempo = dt.id_Tiempo
JOIN DBUGGERS.DimSede ds ON hp.idSede = ds.idSede
LEFT JOIN DBUGGERS.DimMedioPago dm ON hp.idMedioPago = dm.idMedioPago
GROUP BY dt.Anio, dt.Mes, ds.Nombre;
GO

-- 9. 
CREATE VIEW DBUGGERS.vw_Top3CategoriasIngresos AS
WITH RankedCategories AS (
    SELECT
        dt.Anio,
        ds.Nombre AS Sede,
        dc.Nombre AS Categoria,
        SUM(hp.MontoPagado) AS IngresosTotales,
        ROW_NUMBER() OVER (
            PARTITION BY dt.Anio, ds.Nombre 
            ORDER BY SUM(hp.MontoPagado) DESC
        ) AS Ranking
    FROM DBUGGERS.HechoPago hp
    JOIN DBUGGERS.DimTiempo dt ON hp.idTiempo = dt.id_Tiempo
    JOIN DBUGGERS.DimSede ds ON hp.idSede = ds.idSede
    JOIN DBUGGERS.DimCategoriaCurso dc ON hp.idCategoria = dc.idCategoria
    WHERE hp.idMedioPago != (SELECT idMedioPago FROM DBUGGERS.DimMedioPago WHERE Descripcion = 'Sin pago')
    GROUP BY dt.Anio, ds.Nombre, dc.Nombre
)
SELECT Anio, Sede, Categoria, IngresosTotales, Ranking
FROM RankedCategories
WHERE Ranking <= 3;
GO

-- 10. 
CREATE VIEW DBUGGERS.vw_IndiceSatisfaccion AS
WITH SatisfaccionCalculada AS (
    SELECT
        dt.Anio,
        ds.Nombre AS Sede,
        dr.Descripcion AS RangoEtarioProfesor,
        SUM(CASE 
            WHEN db.Descripcion = 'Satisfechos' 
            THEN he.Cantidad ELSE 0 
        END) AS CantidadSatisfechos,
        SUM(CASE 
            WHEN db.Descripcion = 'Neutrales' 
            THEN he.Cantidad ELSE 0 
        END) AS CantidadNeutrales,
        SUM(CASE 
            WHEN db.Descripcion = 'Insatisfechos' 
            THEN he.Cantidad ELSE 0 
        END) AS CantidadInsatisfechos,
        SUM(he.Cantidad) AS TotalEncuestas
    FROM DBUGGERS.HechoEncuesta he
    JOIN DBUGGERS.DimTiempo dt ON he.idTiempo = dt.id_Tiempo
    JOIN DBUGGERS.DimSede ds ON he.idSede = ds.idSede
    JOIN DBUGGERS.DimRangoEtarioProfesor dr ON he.idRangoProfesor = dr.idRango
    JOIN DBUGGERS.DimBloqueSatisfaccion db ON he.idBloqueSatisfaccion = db.idBloque
    GROUP BY dt.Anio, ds.Nombre, dr.Descripcion
)
SELECT
    Anio,
    Sede,
    RangoEtarioProfesor,
    CantidadSatisfechos,
    CantidadNeutrales,
    CantidadInsatisfechos,
    TotalEncuestas,
    ROUND(
        CAST(CantidadSatisfechos AS FLOAT) / NULLIF(TotalEncuestas, 0) * 100, 
        2
    ) AS PorcentajeSatisfechos,
    ROUND(
        CAST(CantidadInsatisfechos AS FLOAT) / NULLIF(TotalEncuestas, 0) * 100, 
        2
    ) AS PorcentajeInsatisfechos,
    ROUND(
        (((CAST(CantidadSatisfechos AS FLOAT) / NULLIF(TotalEncuestas, 0) * 100) - 
          (CAST(CantidadInsatisfechos AS FLOAT) / NULLIF(TotalEncuestas, 0) * 100)) + 100) / 2, 
        2
    ) AS IndiceSatisfaccion
FROM SatisfaccionCalculada
WHERE TotalEncuestas > 0;
GO