CREATE DATABASE DB_Bibliografia;

USE DB_Bibliografia;

-- CREAR TABLA DE PAISES
CREATE TABLE Pais(
Id INT IDENTITY NOT NULL,
CONSTRAINT pk_Pais_Id PRIMARY KEY(Id),
Nombre VARCHAR(50) NOT NULL
)

CREATE UNIQUE INDEX ix_Pais_Nombre 
	ON Pais(Nombre);


--CREAR TABLA DE TIPOS DE PUBLICACION (LIBROS, TESIS,REVISTAS, PERIODICOS)
CREATE TABLE TipoPublicacion (
Id INT IDENTITY NOT NULL,
CONSTRAINT pk_TipoPublicacion_Id PRIMARY KEY(Id),
Nombre VARCHAR(50) NOT NULL 
CONSTRAINT uq_TipoPublicacion UNIQUE (Nombre)
)

CREATE INDEX ix_TipoPublicacion_Nombre
	ON Tipopublicacion(Nombre)

--CREA TABLA DE TEMA
CREATE TABLE Tema (
Id INT IDENTITY NOT NULL,
CONSTRAINT pk_Tema_Id PRIMARY KEY(Id),
NombreTema VARCHAR(120) NOT NULL,
)

CREATE INDEX ix_Tema_NombreTema
	ON Tema(NombreTema)


--CREAR TABLA CIUDAD
CREATE TABLE Ciudad (
Id INT IDENTITY NOT NULL, 
CONSTRAINT pk_Ciudad_Id PRIMARY KEY(Id),
Nombre VARCHAR(100) NOT NULL,
IdPais INT NOT NULL,
CONSTRAINT fk_Ciudad_IdPais 
	FOREIGN KEY (IdPais) REFERENCES Pais(Id)
)

CREATE UNIQUE INDEX ix_Ciudad_Nombre 
	ON Ciudad(Nombre);


--CREAR TABLA EDITORIAL
CREATE TABLE Editorial (
Id INT IDENTITY NOT NULL,
CONSTRAINT pk_Editorial_Id PRIMARY KEY(Id),
NombreEditorial VARCHAR(150) NOT NULL,
IdCiudad INT NOT NULL,
CONSTRAINT fk_Editorial_IdCiudad 
	FOREIGN KEY (IdCiudad) REFERENCES Ciudad(Id)
)

CREATE UNIQUE INDEX ix_Editorial_Ciudad 
	ON Editorial(IdCiudad)


CREATE UNIQUE INDEX ix_Editorial_NombreEditorial 
	ON Editorial(NombreEditorial);


-- CREAR TABLA DE AUTORES (PERSONA O COMPAÑIA)
CREATE TABLE Autor (
    Id INT IDENTITY NOT NULL,
	CONSTRAINT pk_Autor_Id PRIMARY KEY(Id),
    TipoAutor CHAR(1) NOT NULL CONSTRAINT df_Autor_Tipo DEFAULT 'P', -- SI NO SE LE ASIGNA UN VALOR SIEMPRE SERA P : PERSONA,
    Nombres VARCHAR(100) NULL, 
    Apellidos VARCHAR(100) NULL,
    RazonSocial VARCHAR(50) NULL,
    IdPais INT NULL,
    CONSTRAINT fk_Autor_Pais 
		FOREIGN KEY (IdPais) REFERENCES Pais(Id),
    
	--PARA VALIDAR EL TIPO DE AUTOR (SI ES PERSONA NO DEBE LLEVAR RAZON SOCIAL PERO SI NOMBRE Y APELLIDO
	-- Y SI ES COMPAÑIA DEBE TENER UNA RAZON SOCIAL Y NO UN NOMBRE Y UN APELLIDO)
	CONSTRAINT ck_Autor_TipoA CHECK (
        (TipoAutor = 'P' AND RazonSocial IS NULL AND (Nombres IS NOT NULL OR Apellidos IS NOT NULL))
        OR
        (TipoAutor = 'C' AND RazonSocial IS NOT NULL AND Nombres IS NULL AND Apellidos IS NULL)
    )
)


CREATE INDEX ix_Autor_TipoAutor
	ON Autor(TipoAutor)


CREATE INDEX ix_Autor_Nombres
	ON Autor(Nombres)


CREATE INDEX ix_Autor_Apellidos
	ON Autor(Apellidos)


CREATE INDEX ix_Autor_RazonSocial
	ON Autor(RazonSocial)


-- CREAR TABLA DE PUBLICACION EN GENERAL (libros, tesis, revistas, periódicos, etc)
CREATE TABLE Publicacion (
Id INT IDENTITY NOT NULL,
CONSTRAINT pk_Publicacion_Id PRIMARY KEY(Id),
titulo VARCHAR(300) NOT NULL,
edicion VARCHAR(50) NULL,
Año INT NOT NULL, 
CONSTRAINT ck_Publicacion_Año CHECK (Año BETWEEN 1000 AND 2100), --SOLO PERMITE VALORES ENTRE ESTE PERIODO DE TIEMPO
IdEditorial INT NOT NULL,
CONSTRAINT fk_Publicacion_Editorial 
	FOREIGN KEY (IdEditorial) REFERENCES Editorial(Id),
Paginas INT NULL,
CONSTRAINT ck_Publicacion_Paginas CHECK (Paginas IS NULL OR Paginas > 0), --SOLO PERMITE VALORES MAYOR A 0
Signatura VARCHAR(100) NULL,
Isbn VARCHAR(25) NULL, -- PARA LIBROS Y MONOGRAFIAS
IdTipoPublicacion INT NOT NULL,
CONSTRAINT fk_Publicacion_Tipo 
	FOREIGN KEY (IdTipoPublicacion) REFERENCES TipoPublicacion(Id),
--CAMPOS PARA REVISTAS, PERIODICOS Y BOLETINES (SI APLICA)
Issn VARCHAR(25) NULL, 
Volumen INT NULL,
Numero INT NULL,
Periodicidad VARCHAR(50) NULL,

)


-- EL INDICE SOLO APLICA EN FILAS QUE TENGAN UN isbn, SI NO EL INDICE LO IGNORA
CREATE UNIQUE INDEX ix_Publicacion_Isbn 
	ON Publicacion(Isbn) WHERE isbn IS NOT NULL


CREATE INDEX ix_Publicacion_Editorial 
	ON Publicacion(IdEditorial)


CREATE INDEX ix_Publicacion_TipoPublicacion 
	ON Publicacion(IdTipoPublicacion)


--CREAR TABLA DE PUBLICACIONAUTOR
CREATE TABLE PublicacionAutor (
IdPublicacion INT NOT NULL,
IdAutor INT NOT NULL,
CONSTRAINT pk_PublicacionAutor 
	PRIMARY KEY (IdPublicacion, IdAutor),
CONSTRAINT fk_PublicacionAutor_Publicacion 
	FOREIGN KEY (IdPublicacion) REFERENCES Publicacion(Id) ON DELETE CASCADE,
CONSTRAINT fk_PublicacionAutor_Autor 
	FOREIGN KEY (IdAutor) REFERENCES Autor(Id) ON DELETE CASCADE
)
--EL (ON DELETE CASCADE) ES PARA BORRAR AUTOMATICAMENTE LAS REALCIONES SI SE ELIMINA UNA PUBLICACION O UN AUTOR.


CREATE INDEX ix_PublicacionAutor_Autor 
	ON PublicacionAutor(IdAutor)


--CREAR TABLA DE PUBLICACIONTEMA
CREATE TABLE PublicacionTema (
CONSTRAINT pk_PublicacionTema 
	PRIMARY KEY (IdPublicacion, IdTema),
IdPublicacion INT NOT NULL,
CONSTRAINT fk_PublicacionTema_IdPublicacion 
	FOREIGN KEY (IdPublicacion) REFERENCES Publicacion(Id) ON DELETE CASCADE,
IdTema INT NOT NULL,
CONSTRAINT fk_PublicacionTema_IdTema 
	FOREIGN KEY (IdTema) REFERENCES Tema(Id) ON DELETE CASCADE
)


CREATE INDEX ix_PublicacionTema_Tema
	ON PublicacionTema(IdTema);
