SET DATEFIRST 7  
SET ANSI_NULLS OFF  
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
SET LOCK_TIMEOUT-1  
SET QUOTED_IDENTIFIER OFF  

 IF EXISTS (SELECT * FROM SYSOBJECTS WHERE ID=OBJECT_ID('dbo.nvk_AnaliticoFacturasDevoluciones') AND type ='P')
DROP PROC dbo.nvk_AnaliticoFacturasDevoluciones
GO
CREATE PROCEDURE dbo.nvk_AnaliticoFacturasDevoluciones                            
 @Empresa						varchar(5),                              
 @Sucursal						int,                              
 @FechaD						datetime,                              
 @FechaA						datetime,                              
 @AgenteD						varchar(10),                              
 @AgenteA						varchar(10),                              
 @ClienteD						varchar(10),                              
 @ClienteA						varchar(10),                              
 @Usuario						varchar(10),                            
 @ESTACIONTRABAJO				INT    
                               
AS                             
/*                
                
EXEC nvk_AnaliticoFacturasDevoluciones  'NVK',0,'01/09/2025','30/11/2025','00','ZZZ','00','ZZZZZZZZ','JRIVERA4',89                
                
*/                
BEGIN 
DECLARE 
  @DefAgente					VARCHAR(10),                                    
  @TipoAgente					VARCHAR(30),                                    
  @Equipo						INT,                                    
  @NombreAge					varchar(100) ,                                
  @Grupo						varchar(100),
  @Categoria					Varchar(100)
                                    
                              
   IF @Categoria IN ( 'Todos','(Todos)' , '','NULL',NULL) 
   
   SELECT @Categoria='NULL'                              
                            
CREATE TABLE #AgenteSdos( 
	ID					INT IDENTITY(1,1),                                    
	Agente				VARCHAR(10),                                    
	Nombre				varchar(100)null,                                
	Grupo				varchar(100) null)                                    
                                    
SELECT @DefAgente=DefAgente 
  FROM  Usuario 
 WHERE Usuario=@Usuario                                    
                                    
                                    
SELECT @TipoAgente=Tipo, 
@Equipo=Equipo,
@NombreAge =Nombre,
@Grupo=Grupo 
FROM Agente 
WHERE Agente=@DefAgente                                    
                                    
IF  @TipoAgente='Vendedor'                                    
                                    
BEGIN                                     
                                    
  INSERT INTO #AgenteSdos(Agente,Nombre,Grupo)                                    
                                    
  VALUES (@DefAgente,@NombreAge,@Grupo)                                    
                                    
END                                    
                                    
IF  @TipoAgente='Gerente Vtas' AND @Equipo=1                            
                            
BEGIN                             
                           
 IF EXISTS( SELECT * FROM AGENTEREPORTEANALITICO   WHERE ESTACION= @ESTACIONTRABAJO )          
   BEGIN     
     INSERT INTO #AgenteSdos(Agente,nombre,Grupo)                            
                            
  SELECT e.Agente,a.Nombre  ,Grupo                          
    FROM EquipoAgente e 
	LEFT JOIN Agente a ON e.Agente=a.Agente                            
   WHERE e.Equipo = @DefAgente          
	 AND E.Agente IN (SELECT Agente FROM AgenteREPORTEANALITICO WHERE ESTACION=@ESTACIONTRABAJO)    
   END    
    
IF NOT  EXISTS( SELECT * FROM AgenteREPORTEANALITICO   WHERE ESTACION= @ESTACIONTRABAJO )          
   BEGIN     

  INSERT INTO #AgenteSdos(Agente,nombre,Grupo)                            
                            
  SELECT e.Agente,a.Nombre  ,Grupo                          
    FROM EquipoAgente e 
	LEFT JOIN Agente a ON e.Agente=a.Agente                            
  WHERE e.Equipo =  @DefAgente                            
                            
                      
  INSERT INTO #AgenteSdos(Agente,nombre,grupo)                            
   VALUES (@DefAgente,@NombreAge,@Grupo)                            
                            
    END                        
END                            
                            
                            
                            
IF  @TipoAgente='Admon Vtas'-- AND @Equipo=1                            
                            
BEGIN           
    
 IF EXISTS( SELECT * FROM AgenteREPORTEANALITICO   WHERE ESTACION= @ESTACIONTRABAJO )          
   BEGIN     
  INSERT INTO #AgenteSdos(Agente,nombre,grupo)                            
                            
  SELECT Agente,Nombre  ,@Grupo                          
  FROM Agente                            
  WHERE tipo in ('Vendedor','Gerente Vtas','Admon Vtas')      
  AND Agente IN (SELECT Agente FROM AgenteREPORTEANALITICO WHERE ESTACION=@ESTACIONTRABAJO)    
   END    
                            
       IF NOT EXISTS( SELECT * FROM AgenteREPORTEANALITICO   WHERE ESTACION= @ESTACIONTRABAJO )          
   BEGIN     
  INSERT INTO #AgenteSdos(Agente,nombre,grupo)                            
                            
  SELECT Agente,Nombre  ,@Grupo                          
  FROM Agente                            
  WHERE tipo in ('Vendedor','Gerente Vtas','Admon Vtas')      
   END                      
    
END                            
                                        
   SELECT Agente,NOMBRE,grupo                                        
   INTO  #Agente                                        
   FROM #AgenteSdos                                        
   WHERE                                         
  ISNULL(Agente,'') BETWEEN @AgenteD AND @AgenteA                                  
                              
                              
  INSERT INTO #Agente                            
  SELECT 'JQUEZADA','José Alberto Quezada',NULL                            
                            
--SELECT * FROM #Agente                            
                              
 CREATE TABLE #Reporte(                              
  Agrupador							varchar(20)  NULL,                              
  Agente							varchar(10)  NULL,                              
  NombreAgente						varchar(100) NULL,                              
  Cliente							varchar(10)  NULL,                              
  NombreCte							varchar(100) NULL,                              
  Articulo							varchar(max)  NULL,                              
  Descripcion1						varchar(100) NULL,                              
  Facturado							money    NULL,                              
  Devuelto							money    NULL,                              
  Cancelado							money    NULL,                              
  NotaCargo							money    NULL,                              
  NotaCred							money        NULL            
 )                              
                              
 CREATE TABLE #VentaConcluida(                              
  Agente   varchar(10),                              
  NombreAgente varchar(100),                            
  Cliente   varchar(10),                              
  NombreCte  varchar(100),                              
  Articulo  varchar(max),                              
  Descripcion1    varchar(100),                              
  Facturado  money                              
 )      
                              
 CREATE TABLE #VentaCancelada(                              
  Agente varchar(10),                              
  NombreAgente varchar(100),                              
  Cliente   varchar(10),                              
  NombreCte  varchar(100),                              
  Articulo  varchar(max),                           
  Descripcion1    varchar(100),                              
  Cancelado  money                              
 )                              
                              
 CREATE TABLE #VentaDevuelta(                              
  Agente   varchar(10),                              
  NombreAgente varchar(100),                              
  Cliente   varchar(10),                              
  NombreCte  varchar(100),                              
  Articulo  varchar(max),                              
  Descripcion1    varchar(100),                              
  Devuelto  money                              
 )                              
                              
 CREATE TABLE #NCargo(                              
  Agente   varchar(10),                              
  NombreAgente varchar(100),                              
  Cliente   varchar(10),                              
  NombreCte varchar(100),                              
  Articulo  varchar(max),                              
  Descripcion1    varchar(100),                              
  NotaCargo  money                              
 )                              
                              
                           
 CREATE TABLE #NotaCred(                              
  Agente   varchar(10),                             
  NombreAgente varchar(100),                              
  Cliente   varchar(10),                              
  NombreCte varchar(100),                              
  Articulo  varchar(max),                              
  Descripcion1    varchar(100),                              
  NotaCred  money                              
 )                    
 
 
 
 -- Ventas realizadas por Agente concluidas         --  SELECT * FROM VENTATCALC WHERE CLIENTE='7748' AND MOVID='NVK16944'                            
 INSERT INTO #VentaConcluida                              
 SELECT ISNULL(v.AgenteMovimiento,'Vta Sn/Agt'),a.Nombre,v.Cliente,c.Nombre,CONCAT(v.Mov,'-',v.MovID,' ',CONVERT(varchar,v.FechaEmision,101),' ',CONVERT(varchar,Venta.Vencimiento,101)),NULL,
 SUM(ImporteFactura) AS ImporteTotal                               
  FROM Venta
  JOIN nvk_vw_VentasNetas_Detalle_Cliente	v				ON venta.Mov=v.Mov and venta.MovID=v.MovID AND v.Estatus IN ('CONCLUIDO','CANCELADO') AND v.Mov NOT IN ('Factura Activo Fijo')
  JOIN Cte c ON v.Cliente = c.Cliente                              
  JOIN #Agente a ON v.AgenteMovimiento = a.Agente                              
 WHERE v.FechaEmision BETWEEN @FechaD AND @FechaA                              
   AND v.Empresa=@Empresa                              
   AND ISNULL(C.Categoria,'') = CASE WHEN @Categoria ='NULL' THEN ISNULL(C.Categoria,'') ELSE @Categoria END                              
   AND Venta.Agente BETWEEN @AgenteD AND @AgenteA                              
   AND Venta.Cliente BETWEEN @ClienteD AND @ClienteA                              
 GROUP BY v.AgenteMovimiento,a.Nombre,v.Cliente,c.Nombre,v.Mov,v.MovID,v.FechaEmision,Venta.Vencimiento                              
 ORDER BY v.AgenteMovimiento,a.Nombre,v.Cliente,v.Mov,v.MovID,v.FechaEmision

 

 ---- Ventas realizados por Agente canceladas                              
 INSERT INTO #VentaCancelada                              
                              
SELECT ISNULL(v.AgenteMovimiento,'Vta Sn/Agt'),a.Nombre,v.Cliente,c.Nombre,CONCAT(v.Mov,'-',v.MovID,' ',CONVERT(varchar,v.FechaEmision,101),' ',CONVERT(varchar,Venta.Vencimiento,101)),NULL,
 ImporteCancelado 
 FROM nvk_vw_VentasNetas_Detalle_Cliente	v
   LEFT JOIN Venta				ON venta.Mov=v.Mov and venta.MovID=v.MovID AND v.Estatus IN ('CONCLUIDO','CANCELADO') AND v.Mov NOT IN ('Factura Activo Fijo')
   JOIN Cte c ON v.Cliente = c.Cliente                              
   JOIN #Agente a ON v.AgenteMovimiento = a.Agente                               
 WHERE v.FechaEmision BETWEEN @FechaD AND @FechaA                              
 AND v.Empresa=@Empresa                              
 AND v.AgenteMovimiento BETWEEN @AgenteD AND @AgenteA                             
 AND COALESCE(v.ImporteCancelado,0) > 0
 AND ISNULL(C.Categoria,'') = CASE WHEN @Categoria ='NULL' THEN ISNULL(C.Categoria,'') ELSE @Categoria END                              
 AND v.Cliente BETWEEN @ClienteD AND @ClienteA                              
 GROUP BY v.AgenteMovimiento,a.Nombre,v.Cliente,c.Nombre,v.Mov,v.MovID,v.FechaEmision,Venta.Vencimiento,ImporteCancelado                              
 ORDER BY v.AgenteMovimiento,a.Nombre,v.Cliente,v.Mov,v.MovID,v.FechaEmision

 ---- Devoluciones por Agente --                              
 INSERT INTO #VentaDevuelta                              
 SELECT ISNULL(v.AgenteMovimiento,'Vta Sn/Agt'),a.Nombre,v.Cliente,c.Nombre,CONCAT(v.Mov,'-',v.MovID,' ',CONVERT(varchar,v.FechaEmision,101),' ',CONVERT(varchar,Venta.Vencimiento,101)),NULL,
 v.ImporteDevuelto 
 FROM nvk_vw_VentasNetas_Detalle_Cliente	v
 LEFT JOIN Venta				ON venta.Mov=v.Mov and venta.MovID=v.MovID AND v.Estatus IN ('CONCLUIDO','CANCELADO') AND v.Mov NOT IN ('Factura Activo Fijo')
 JOIN Cte c ON v.Cliente = c.Cliente                               
 JOIN #Agente a ON v.AgenteMovimiento = a.Agente                              
 WHERE v.FechaEmision BETWEEN @FechaD AND @FechaA                              
 AND v.Empresa=@Empresa                              
 AND COALESCE(v.ImporteDevuelto,0) > 0
 AND ISNULL(C.Categoria,'') = CASE WHEN @Categoria ='NULL' THEN ISNULL(C.Categoria,'') ELSE @Categoria END                              
 AND v.AgenteMovimiento BETWEEN @AgenteD AND @AgenteA                              
 AND v.Cliente BETWEEN @ClienteD AND @ClienteA                              
 GROUP BY v.AgenteMovimiento,a.Nombre,v.Cliente,c.Nombre,v.Mov,v.MovID,v.FechaEmision,Venta.Vencimiento,ImporteDevuelto                           
 ORDER BY v.AgenteMovimiento,a.Nombre,v.Cliente,v.Mov,v.MovID,v.FechaEmision

 -- Diversos de notas de crédito por Agente --                              
                        
 ---- Devoluciones por Agente --                              
 INSERT INTO #NCargo                              
 SELECT ISNULL(v.AgenteMovimiento,'Vta Sn/Agt'),a.Nombre,v.Cliente,c.Nombre,CONCAT(v.Mov,'-',v.MovID,' ',CONVERT(varchar,v.FechaEmision,101),' ',CONVERT(varchar,Venta.Vencimiento,101)),NULL,
 v.ImporteCancelNCargo 
 FROM nvk_vw_VentasNetas_Detalle_Cliente	v
 LEFT JOIN Venta				ON venta.Mov=v.Mov and venta.MovID=v.MovID AND v.Estatus IN ('CONCLUIDO','CANCELADO') AND v.Mov NOT IN ('Factura Activo Fijo')
 JOIN Cte c ON v.Cliente = c.Cliente                               
 JOIN #Agente a ON v.AgenteMovimiento = a.Agente                              
 WHERE v.FechaEmision BETWEEN @FechaD AND @FechaA                              
 AND v.Empresa=@Empresa                              
 AND COALESCE(v.ImporteCancelNCargo,0) > 0
 AND ISNULL(C.Categoria,'') = CASE WHEN @Categoria ='NULL' THEN ISNULL(C.Categoria,'') ELSE @Categoria END                              
 AND v.AgenteMovimiento BETWEEN @AgenteD AND @AgenteA                              
 AND v.Cliente BETWEEN @ClienteD AND @ClienteA                              
 GROUP BY v.AgenteMovimiento,a.Nombre,v.Cliente,c.Nombre,v.Mov,v.MovID,v.FechaEmision,Venta.Vencimiento,ImporteCancelNCargo                           
 ORDER BY v.AgenteMovimiento,a.Nombre,v.Cliente,v.Mov,v.MovID,v.FechaEmision



  ---- Devoluciones por Agente --                              
 INSERT INTO #NotaCred                              
 SELECT ISNULL(v.AgenteMovimiento,'Vta Sn/Agt'),a.Nombre,v.Cliente,c.Nombre,CONCAT(v.Mov,'-',v.MovID,' ',CONVERT(varchar,v.FechaEmision,101),' ',CONVERT(varchar,Venta.Vencimiento,101)),NULL,
 v.ImporteNotaCred 
 FROM nvk_vw_VentasNetas_Detalle_Cliente	v
 LEFT JOIN Venta				ON venta.Mov=v.Mov and venta.MovID=v.MovID AND v.Estatus IN ('CONCLUIDO','CANCELADO') AND v.Mov NOT IN ('Factura Activo Fijo')
 JOIN Cte c ON v.Cliente = c.Cliente                               
 JOIN #Agente a ON v.AgenteMovimiento = a.Agente                              
 WHERE v.FechaEmision BETWEEN @FechaD AND @FechaA                              
 AND v.Empresa=@Empresa
 AND COALESCE(v.ImporteNotaCred,0) > 0
 AND ISNULL(C.Categoria,'') = CASE WHEN @Categoria ='NULL' THEN ISNULL(C.Categoria,'') ELSE @Categoria END                              
 AND v.AgenteMovimiento BETWEEN @AgenteD AND @AgenteA                              
 AND v.Cliente BETWEEN @ClienteD AND @ClienteA                              
 GROUP BY v.AgenteMovimiento,a.Nombre,v.Cliente,c.Nombre,v.Mov,v.MovID,v.FechaEmision,Venta.Vencimiento,ImporteNotaCred                           
 ORDER BY v.AgenteMovimiento,a.Nombre,v.Cliente,v.Mov,v.MovID,v.FechaEmision


 INSERT INTO #Reporte (Agrupador,Agente,NombreAgente,Cliente,NombreCte,Articulo,Descripcion1,Facturado)                              
 SELECT      '1',  Agente,NombreAgente,Cliente,NombreCte,Articulo,Descripcion1,Facturado FROM #VentaConcluida                              
                              
 -- Se insertan las ventas canceladas --                              
 INSERT INTO #Reporte (Agrupador,Agente,NombreAgente,Cliente,NombreCte,Articulo,Descripcion1,Cancelado)                            
 SELECT      '1',  Agente,NombreAgente,Cliente,NombreCte,Articulo,Descripcion1,Cancelado FROM #VentaCancelada                              
 --SELECT      '1',  Agente,NombreAgente,Cancelado FROM #VentaCancelada                              
                              
 -- Se insertan las ventas devueltas --                              
 INSERT INTO #Reporte (Agrupador,Agente,NombreAgente,Cliente,NombreCte,Articulo,Descripcion1,Devuelto)                      
 SELECT      '1',  Agente,NombreAgente,Cliente,NombreCte,Articulo,Descripcion1,Devuelto FROM #VentaDevuelta                              
              
                              
  --Se insertan los diversos                              
 INSERT INTO #Reporte (Agrupador,Agente,NombreAgente,Cliente,NombreCte,Articulo,Descripcion1,NotaCargo)                           
 SELECT      '1',     Agente,NombreAgente,Cliente,NombreCte,Articulo,Descripcion1,NotaCargo FROM #NCargo                              
                              
   -- ANTICIPOS                        
    INSERT INTO #Reporte (Agrupador,Agente,NombreAgente,Cliente,NombreCte,Articulo,Descripcion1,NotaCred)                              
 SELECT      '1',     Agente,NombreAgente,Cliente,NombreCte,Articulo,Descripcion1,NotaCred FROM #NotaCred           
                          
                       
 -- Se crea la tabla fisica que almacenará el reporte                              
                              
 IF EXISTS (SELECT TOP (1) 0 FROM sysobjects s WHERE s.id = OBJECT_ID ('repAnaliticoFacAgentCteArtDoc') AND s.type = 'U')                              
  DROP TABLE repAnaliticoFacAgentCteArtDoc                              
                              
  CREATE TABLE repAnaliticoFacAgentCteArtDoc(                              
  Agrupador					varchar(20)  NULL,                              
  Agente					varchar(10)  NULL,                              
  NombreAgente				varchar(100) NULL,                              
  Cliente					varchar(10)  NULL,                              
  NombreCte					varchar(100) NULL,                              
  Articulo					varchar(max)  NULL,                        
  Descripcion1				varchar(100) NULL,                              
  Facturado					money    NULL,                              
  Devuelto					money    NULL,                              
  Cancelado					money    NULL,                              
  NotaCargo					money    NULL,                              
  NotaCred					money        NULL
 )                              
                              
 INSERT INTO repAnaliticoFacAgentCteArtDoc                              
 SELECT                               
  Agrupador
  ,Agente                                     
  ,NombreAgente                                
  ,Cliente                
  ,NombreCte                                 
  ,Articulo                                 
  ,Descripcion1                                   
  ,Facturado
  ,Devuelto
  ,Cancelado
  ,NotaCargo
  ,NotaCred
 FROM #Reporte                              
 ORDER BY Agrupador,Agente ASC,NombreAgente ASC,Cliente ASC,NombreCte ASC,Articulo ASC                             
                              
                             
 SELECT * FROM repAnaliticoFacAgentCteArtDoc ORDER BY Agente,Cliente,Articulo                              
                              
                              
END
