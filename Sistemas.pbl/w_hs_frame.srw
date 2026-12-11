forward
global type w_hs_frame from w_grampa_frame
end type
type rbb_1 from ribbonbar within w_hs_frame
end type
end forward

global type w_hs_frame from w_grampa_frame
string title = "Sistema Integrado"
string menuname = "m_hs"
windowdockstate windowdockstate = windowdockstatetabbedwindow!
boolean tabbedview = true
boolean maximizealltabbedsheets = true
event ue_quitar_menu ( )
event ue_evaluar_panel_acciones ( )
event ue_salir ( )
event ue_appmenu_clicked ( long itemhandle )
event ue_sheet_closed ( )
event ue_ribbon_click ( long al_handle )
rbb_1 rbb_1
end type
global w_hs_frame w_hs_frame

type prototypes
Function Boolean SetMenu(LongPtr hWnd, LongPtr hMenu) Library "user32.dll"
Function Boolean DrawMenuBar(LongPtr hWnd) Library "user32.dll"
FUNCTION ulong GetWindowLongW (ulong hWnd, int nIndex) LIBRARY "user32.dll"
FUNCTION ulong SetWindowLongW (ulong hWnd, int nIndex, ulong dwNewLong) LIBRARY "user32.dll"
FUNCTION boolean LockWindowUpdate(ulong hWndLock) LIBRARY "user32.dll"
end prototypes

type variables
boolean lb_primera_entrada = true
String is_app_path,is_user,is_tag_modulo
uo_configuracion_regional uo_regional
Date idt_fecha_contabilidad
str_fa_param str_para
str_tr_param str_param
str_fa_carg_ped str_formato
str_aplica_links str_aplica_links
str_fa_carg_ped str_pedi
str_in_parametros str_in
Integer ii_no_integra_factura
Long il_captura_quilate
String is_para_ctrl_existencia,is_costo_de_prod_o_bodega,is_tipo_inve
end variables

forward prototypes
public function integer wf_set_panel_visible (string as_tag, boolean ab_visible)
public subroutine wf_set_panel (boolean ab_val)
public function integer wf_set_button_visible (string as_tag, boolean ab_visible)
public subroutine wf_configurar_panel_acciones (boolean ab_nuevo, boolean ab_guardar, boolean ab_eliminar, boolean ab_imprimir, boolean ab_exportar)
public function integer wf_set_category_visible (string as_tag, boolean ab_visible)
public subroutine wf_selec_formato (ref integer ai_existe, ref boolean ab_aceptar, ref string as_tipo_formato, ref string as_forma_formato)
public function boolean wf_habilitar_factura ()
public subroutine wf_in_param ()
end prototypes

event ue_quitar_menu();// Desvincular el menú de Windows de la ventana MDI
//SetMenu(Handle(this), 0)

// Forzar a Windows a redibujar el marco sin el espacio del menú
DrawMenuBar(Handle(this))

// Forzar reajuste de la RibbonBar y el área MDI
this.TriggerEvent(Resize!)
end event

event ue_evaluar_panel_acciones();//Window lw_sheet
// mdi_1.SetRedraw(False)
//// Obtener la ventana activa actual dentro del Frame MDI
//lw_sheet = this.GetActiveSheet()

//If IsValid(lw_sheet) Then
//    this.wf_set_panel( True)
//Else
    
//    this.wf_set_panel( false)
//End If

//mdi_1.SetRedraw(True)
// Evento de usuario: w_hs_frame.ue_evaluar_panel_acciones()
Window lw_sheet
RibbonCategoryItem lr_cat

lw_sheet = this.GetActiveSheet()

If IsValid(lw_sheet) Then
    // 1. Mostrar la pestaña de acciones
    this.wf_set_category_visible("CAT_ACCIONES", True)

    // Acción "Aprobar Pedido": solo visible para w_captura_pedidos
    this.wf_set_button_visible("BTN_ACCION_APROBAR_PEDIDO", Lower(lw_sheet.ClassName()) = "w_captura_pedidos")

    // 2. Seleccionar automáticamente la pestaña "Acciones" para que quede activa
    If rbb_1.GetItemByTag("CAT_ACCIONES", lr_cat) = 1 Then
        rbb_1.SetActiveCategory(lr_cat.ItemHandle)
    End If
Else
    // Al no haber ventanas abiertas, ocultar la pestaña
    this.wf_set_category_visible("CAT_ACCIONES", False)
    this.wf_set_button_visible("BTN_ACCION_APROBAR_PEDIDO", False)
End If

// Forzar repintado del área cliente MDI
mdi_1.SetRedraw(False)
mdi_1.SetRedraw(True)
end event

event ue_salir();// Evento ue_salir() en w_hs_frame - SIN ARGUMENTOS

 close (This)
end event

event ue_sheet_closed();// Evento ue_sheet_closed() en w_hs_frame
Window lw_active

// Como se ejecutó con POST, GetActiveSheet() ya devuelve la ventana que quedó al frente
lw_active = This.GetActiveSheet()
//Messagebox('','exito')
If Not IsValid(lw_active) Then
	This.SetRedraw(False)
	 wf_set_panel_visible("PAN_ACCIONES_CAT1", False)
	 wf_set_panel_visible("PAN_ACCIONES_CAT2", False)
	 wf_set_panel_visible("PAN_ACCIONES_CAT3", False)
	 wf_set_panel_visible("PAN_ACCIONES_CAT5", False)
	 wf_set_panel_visible("PAN_ACCIONES_CAT6", False)
	 wf_set_panel_visible("PAN_ACCIONES_DOC", False)
	 
	 This.SetRedraw(True)
End If
end event

public function integer wf_set_panel_visible (string as_tag, boolean ab_visible);// Función de Ventana: wf_set_panel_visible(string as_tag, boolean ab_visible)
// Retorna: 1 = Éxito, -1 = Error o Tag no encontrado

RibbonPanelItem lr_panel

// 1. Obtener una copia del panel directamente por su Tag (busca en toda la barra)
If rbb_1.GetItemByTag(as_tag, lr_panel) = 1 Then
    
    // 2. Modificar la visibilidad (True o False)
    lr_panel.Visible = ab_visible
    
    // 3. Aplicar el cambio a la RibbonBar usando SetItem
    Return rbb_1.SetItem(lr_panel)
End If

Return -1 // No se encontró ningún panel con ese Tag
end function

public subroutine wf_set_panel (boolean ab_val);wf_set_panel_visible("PAN_ACCIONES_CAT1", ab_val)
wf_set_panel_visible("PAN_ACCIONES_CAT2", ab_val)
wf_set_panel_visible("PAN_ACCIONES_CAT3", ab_val)
wf_set_panel_visible("PAN_ACCIONES_CAT4", ab_val)
wf_set_panel_visible("PAN_ACCIONES_CAT5", ab_val)
wf_set_panel_visible("PAN_ACCIONES_CAT6", ab_val)
wf_set_panel_visible("PAN_ACCIONES_DOC", ab_val)

end subroutine

public function integer wf_set_button_visible (string as_tag, boolean ab_visible); 
RibbonLargeButtonItem lr_large
RibbonSmallButtonItem lr_small
Integer li_rtn

 
If rbb_1.GetItemByTag(as_tag, lr_large) = 1 Then
    lr_large.Visible = ab_visible
    li_rtn = rbb_1.SetItem(lr_large)
    rbb_1.SetRedraw(True)
    Return li_rtn
End If

 
If rbb_1.GetItemByTag(as_tag, lr_small) = 1 Then
    lr_small.Visible = ab_visible
    li_rtn = rbb_1.SetItem(lr_small)
    rbb_1.SetRedraw(True)
    Return li_rtn
End If


Return -1
end function

public subroutine wf_configurar_panel_acciones (boolean ab_nuevo, boolean ab_guardar, boolean ab_eliminar, boolean ab_imprimir, boolean ab_exportar); 
//rbb_1.SetRedraw(False)


//this.wf_set_button_visible("BTN_ACC_GUARDAR",  ab_guardar)

//this.wf_set_button_visible("BTN_ACC_IMPRIMIR", ab_imprimir)
//this.wf_set_button_visible("BTN_ACC_EXPORTAR", ab_exportar)

//rbb_1.SetRedraw(True)

//If Pos(ls_tag, "BTN_ACCION_GRABAR") > 0 Then
//    this.wf_set_button_visible("BTN_ACC_GUARDAR",  ab_guardar)
//ElseIf Pos(ls_tag, "BTN_ACCION_INSERTAR") > 0 Then
//    this.wf_set_button_visible("BTN_ACC_NUEVO",    ab_nuevo)
//ElseIf Pos(ls_tag, "BTN_ACCION_ELIMINAR") > 0 Then
//    this.wf_set_button_visible("BTN_ACC_ELIMINAR", ab_eliminar)
//ElseIf Pos(ls_tag, "BTN_ACCION_GUARDAR_COMO") > 0 Then 
//    lw_activa.TriggerEvent("ue_save_as") 
//ElseIf Pos(ls_tag, "BTN_ACCION_VISTA_PRELIMINAR") > 0 Then 
//    lw_activa.TriggerEvent("ue_vista") 
//ElseIf Pos(ls_tag, "BTN_ACCION_IMPRIMIR") > 0 Then 
//    lw_activa.TriggerEvent("ue_imprimir") 
//ElseIf Pos(ls_tag, "BTN_ACCION_CERRAR") > 0 Then 
//    close(lw_activa)
//End If
end subroutine

public function integer wf_set_category_visible (string as_tag, boolean ab_visible);// Función de Ventana: wf_set_category_visible(string as_tag, boolean ab_visible)
// Retorna: 1 = Modificado exitosamente, -1 = Error o Tag no encontrado

RibbonCategoryItem lr_cat

// 1. Obtener la categoría por su Tag (ej. "CAT_ACCIONES")
If rbb_1.GetItemByTag(as_tag, lr_cat) = 1 Then
    // 2. Modificar visibilidad
    lr_cat.Visible = ab_visible
    
    // 3. Aplicar el cambio a la RibbonBar
    Return rbb_1.SetItem(lr_cat)
End If

Return -1
end function

public subroutine wf_selec_formato (ref integer ai_existe, ref boolean ab_aceptar, ref string as_tipo_formato, ref string as_forma_formato);/* Esta función verifica cuantos formatos existen del documento
solicitado, si hay más de uno abre la ventana de selección, si sólo
hay uno toma el datawindow del mismo y abre la ventana principal*/

String	ls_dberror

SELECT count(*) 
 INTO :ai_existe
    FROM faaforma  
   WHERE (faaforma.forma_tipo_formato = :as_tipo_formato ) AND  
         (faaforma.forma_formato =:as_forma_formato);   

if ai_existe <= 0 then
	mensaje("Atención ","No se ha configurado el formato del documento, por favor contacte al personal de soporte, o al programador..gracias", "")
	ab_aceptar = false
	return
End If

If ai_existe = 1 then
	// Sólo hay un formato no abre ventana selección de formatos
	  SELECT faaforma.forma_datawindow  
	 INTO :str_formato.datawindow 
	 FROM faaforma  
   WHERE (faaforma.forma_tipo_formato = :as_tipo_formato ) AND  
         (faaforma.forma_formato = :as_forma_formato);   
	
	if sqlca.sqlcode = -1 then
		ls_dberror = sqlca.sqlerrtext
		mensaje("Atención ","Error al leer el formato del documento", ls_dberror)
		ab_aceptar = false
		return
	End If
	
	//Scrip que asigna el datawindow de listas de empaques de facturas
	if as_forma_formato = 'LEMPQ' then
	  integer li_pos
	  li_pos = pos(str_formato.datawindow,"_pedi_")
     str_formato.datawindow2	= left(str_formato.datawindow,li_pos)+"fact_"+mid(str_formato.datawindow,li_pos + 6)	  
   end if
end  if

ab_aceptar = true

end subroutine

public function boolean wf_habilitar_factura (); 
String	ls_autoriza_s_n,ls_autoriza
is_user =''
if This.str_aplica_links.controla_modificaciones =1 then /*Controla modificaciones*/	
	is_user ='yes'
	openwithparm(w_dg_man_clave,ls_autoriza)
	
	ls_autoriza_s_n = Message.StringParm 
	
	CHOOSE CASE ls_autoriza_s_n
	CASE '1'	//Usuario Autorizado
	CASE '2'	//Usuario no Autorizado
		messagebox('Atención ','Estimado Usuario Ud. no está autorizado para Activar Facturas, consulte a su Supervisor...!!!')
		 
		return false
	CASE ELSE
	 
		return false
	END CHOOSE

end if

/**/
If is_user <> 'yes' then	//Si no pasó por control de modificaciones	
	//OpenSheetWithparm(w_fa_man_clave_pedido,0,this,0, Original!)	
	OpenWithParm(w_fa_man_clave_pedido, this)
	is_user = message.stringparm;
	If is_user = "*" then		 
		return false
	end if
	
	is_user ='yes'
	openwithparm(w_dg_man_clave,this)
	
	ls_autoriza_s_n = Message.StringParm 
	
	CHOOSE CASE ls_autoriza_s_n
	CASE '1'	//Usuario Autorizado
	CASE '2'	//Usuario no Autorizado
		messagebox('Atención ','Estimado Usuario Ud. no está autorizado para Activar Facturas, consulte a su Supervisor...!!!')
		 
		return false
	CASE ELSE
		 
		return false
	END CHOOSE
	
end if
Return true
end function

public subroutine wf_in_param ();string ls_titulo_kardex
  SELECT para_captura_quilate,Isnull(inaparam.para_titulo_kardex,''),
		   Isnull(inaparam.para_costo_aplicado,''),isnull(para_uso_desglose,'N'),
			isnull(para_codigo_menu_acc,'XY'),isNull(para_integrado_factura,0),isNull(para_control_existencia,'P'),isNull(para_anio,0)
    INTO :il_captura_quilate,:ls_titulo_kardex,:is_costo_de_prod_o_bodega,
	  	   :is_tipo_inve,:str_in.codigo_menu_acc,:ii_no_integra_factura,:is_para_ctrl_existencia,:str_in.year
    FROM inaparam
    WHERE (para_g_financiero = :str.g_financiero AND
  		  para_empresa = :str.empresa);
end subroutine

on w_hs_frame.create
int iCurrent
call super::create
if IsValid(this.MenuID) then destroy(this.MenuID)
if this.MenuName = "m_hs" then this.MenuID = create m_hs
this.rbb_1=create rbb_1
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.rbb_1
end on

on w_hs_frame.destroy
call super::destroy
if IsValid(MenuID) then destroy(MenuID)
destroy(this.rbb_1)
end on

event open;call super::open;Integer li_rc,li_ann,li_mes,li_rtn
String ls_retorno, ls_dir


ls_dir = Space(512)
GetCurrentDirectory(512, ls_dir)
is_app_path = Trim(ls_dir)

uo_regional = create uo_configuracion_regional 

uo_regional.of_getvalores()
uo_regional.of_setvalores()

if lb_primera_entrada then
	//open(w_acceso)
	open(w_login_modern)
	ls_retorno = message.stringparm
	if ls_retorno <> 'OK' then
		halt close
	end if
	lb_primera_entrada = false
end if

 


li_rc = rbb_1.ImportFromXMLFile("ribbon_sistema.xml")
If li_rc <> 1 Then
    MessageBox("Error", "Fallo al inicializar la RibbonBar. Código: " + String(li_rc), StopSign!)
End If

IF gnv_seg.of_cargar_permisos(str.usuario) = 1 THEN
    gnv_seg.of_aplicar_ribbon(rbb_1)
END IF

// Ocultar la categoría unificada de acciones al iniciar la aplicación
this.wf_set_category_visible("CAT_ACCIONES", False)
// La acción "Aprobar Pedido" solo aparece con w_captura_pedidos activa
this.wf_set_button_visible("BTN_ACCION_APROBAR_PEDIDO", False)

//selecciona el nombre de la empresa
  SELECT dgmempre.empr_razon_social  , empr_acceso_especial, empr_valor_fixing, isnull(empr_clave_estados_de_cuenta,''), empr_bodegas_definidas, isnull(empr_bodega1,''), isnull(empr_bodega2,''), isnull(empr_bodega3,''), isnull(empr_bodega4,''), isnull(empr_bodega5,''), isnull(empr_bodega6,''), isnull(empr_bodega7,'')
    INTO :str.nombre_empresa , :str.empr_acceso_especial, :str.valor_fixing, :str.clave_estado_de_cuenta, :str.bodegas_definidas, :str.bodega1, :str.bodega2, :str.bodega3, :str.bodega4, :str.bodega5, :str.bodega6, :str.bodega7
    FROM dgmempre  
   WHERE ( dgmempre.empr_g_financiero = :str.g_financiero ) AND  
         ( dgmempre.empr_empresa = :str.empresa ) ;
			if sqlca.sqlcode = -1 then
				gf_mensaje('','Error al seleccionar el nombre de la empresa '+sqlca.sqlerrtext,1,1,'E')
			end if
//sle_1.text = str.nombre_empresa + ' - HYMSOFT V 2.0'
This.title = str.nombre_empresa	+ ' SISTEMA INTEGRADO HymSoft V 2.0'	
 
 str_para.bodega_en_transito = 'BTZL'
 str_para.ubicacion_en_transito = 'NU'
 str_para.ano = Year(Date(gf_fecha_serv()))

 String ls_factura_activa_fa,ls_inventario_activa_in,ls_cxc_activa_cc,ls_cxp_activa_cp
Integer li_habilita_links,li_control_modif

gf_aplica_links(ls_factura_activa_fa,ls_inventario_activa_in,ls_cxc_activa_cc,ls_cxp_activa_cp,li_habilita_links,li_control_modif)

If isNull(ls_factura_activa_fa) then ls_factura_activa_fa =''
If isNull(ls_inventario_activa_in) then ls_inventario_activa_in =''
If isNull(ls_cxc_activa_cc) then ls_cxc_activa_cc =''
If isNull(ls_cxp_activa_cp) then ls_cxp_activa_cp =''
If isNull(li_habilita_links) then li_habilita_links =0
If isNull(li_control_modif) then li_control_modif =0

str_aplica_links.factura_activa_fa = ls_factura_activa_fa
str_aplica_links.inventario_activa_in = ls_inventario_activa_in
str_aplica_links.cxc_activa_cc = ls_cxc_activa_cc
str_aplica_links.cxp_activa_cp = ls_cxp_activa_cp
str_aplica_links.habilita_links = li_habilita_links
/*0 no controla o se produjo error, 1 = Controla mofificaciones */
str_aplica_links.controla_modificaciones = li_control_modif
 
 
wf_set_panel(false)
this.Post Event ue_post_open()
this.Post Event ue_quitar_menu()
// Vigila la cinta: el doble clic en una pestana la deja minimizada sin redibujarla (ver evento timer)
Timer(0.2, This)
end event

event resize;call super::resize;// Evento Resize de w_frame
If sizetype = 1 Then Return

// 1. RibbonBar pegada arriba al ancho total
rbb_1.Move(0, 0)
rbb_1.Width = this.WorkSpaceWidth()

// 2. mdi_1 (contenedor de sheets) pegado inmediatamente bajo la RibbonBar
mdi_1.X = 0
mdi_1.Y = rbb_1.Height
mdi_1.Width = This.WorkSpaceWidth()
mdi_1.Resize(this.WorkSpaceWidth(), this.WorkSpaceHeight() - rbb_1.Height)

end event

event closequery;call super::closequery; 
Integer li_resp

li_resp = MessageBox("Confirmación - HymSoft", &
                     "¿Está seguro de que desea salir de la aplicación?", &
                     Question!, &
                     YesNo!, &
                     2)

If li_resp = 2 Then
    Return 1
Else
    Return 0
End If 
end event

event ue_post_open; 
this.WindowState = Maximized!
gf_fa_param()	
 
If IsValid(mdi_1) Then
    mdi_1.SetRedraw(False)
    mdi_1.SetRedraw(True)
End If
end event

event timer;// PowerBuilder 2025 R2: al hacer doble clic en una pestana la cinta queda minimizada
// internamente pero se ve expandida y sus botones no responden. Se restaura.
If rbb_1.IsMinimized() Then rbb_1.SetMinimized(False)
end event

type rbb_1 from ribbonbar within w_hs_frame
event ue_ribbon_click ( long al_handle )
event ue_appmenu_click ( long itemhandle,  long index,  long subindex )
event ue_menu_click ( long al_handle,  long al_index,  long al_subindex )
integer width = 1431
integer height = 476
long backcolor = 15132390
integer textsize = -9
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Arial"
end type

event ue_ribbon_click(long al_handle);// Evento de usuario en w_frame: ue_ribbon_click(long al_handle)
RibbonLargeButtonItem lr_large
RibbonSmallButtonItem lr_small
RibbonMenuItem lr_item
PowerObject lpo_item

Integer	li_existe = 0
Boolean	lb_aceptar = false
window lw_activa
String ls_tag
str_fa_formato lstr_datawindow	

lw_activa = Parent.GetActiveSheet()

SetCurrentDirectory(is_app_path)

 
 
// 1. Identificar si el clic provino de una opción del submenú
If this.GetItem(al_handle, lr_item) = 1 Then
    ls_tag = Trim(lr_item.Tag)

ElseIf this.GetSmallButton(al_handle, lr_small) = 1 Then
    ls_tag = Trim(lr_small.Tag)

ElseIf this.GetLargeButton(al_handle, lr_large) = 1 Then
    ls_tag = Trim(lr_large.Tag)
End If

 
 

If IsNull(ls_tag) Or ls_tag = "" Then Return
// Bloquea el repintado de la ventana principal
// 1. Bloquear a nivel de sistema operativo todo el frame
LockWindowUpdate(Handle(Parent)) // o Handle(w_frame)
 Parent.PostEvent('ue_evaluar_panel_acciones')
 Boolean lb_ver, lb_ejec

IF Left(Upper(Trim(ls_tag)), 11) <> "BTN_ACCION_" THEN
	IF NOT gnv_seg.of_get_permiso(ls_tag, lb_ver, lb_ejec) OR NOT lb_ejec THEN
		LockWindowUpdate(0)
		MessageBox("Acceso Denegado", "No cuenta con permisos para ejecutar esta opción.", StopSign!)
		RETURN
	END IF
END IF
Choose Case ls_tag	 
	Case 'Close'
		Parent.triggerevent('ue_salir')
	Case 'BTN_CAPTURA'
		SetPointer(HourGlass!)	
//		wf_set_panel_visible("PAN_ACC_EDICION", True)
//		wf_set_panel_visible("PAN_ACC_DOC", True)
		if str.imprime_fiscal = 1 then	//Facturacion de Pesos, decimales en la cantidad
			OpenSheetWithparm(w_facturacion_fiscal,0,Parent,0, Original!)			
		else					
			OpenSheetWithparm(w_facturacion,ls_tag, Parent, 0, Layered! ) 
			IF IsValid(w_facturacion) THEN
					w_facturacion.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
			parent.Post Event ue_evaluar_panel_acciones()
		end if
		SetPointer(Arrow!)
	Case 'BTN_COTIZACIONES'
		//wf_set_panel_visible("PAN_ACCIONES_CAT1", True)
//		wf_set_panel_visible("PAN_ACC_EDICION", True)
//		wf_set_panel_visible("PAN_ACC_DOC", True)
		if str.imprime_fiscal = 1 or pos(upper(str.empr_acceso_especial),'CITY') > 0 then
			OpenSheet(w_captura_proformas_fiscal,Parent,0,Original!)
		else
			OpenSheetWithParm(w_captura_proformas,ls_tag,Parent,0,Original!)
			IF IsValid(w_captura_proformas) THEN
					w_captura_proformas.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
			parent.Post Event ue_evaluar_panel_acciones()
		end if
	Case 'BTN_PEDIDOS'
//		wf_set_panel_visible("PAN_ACC_EDICION", True)
//		wf_set_panel_visible("PAN_ACC_DOC", True)
		OpenSheetWithParm(w_captura_pedidos,ls_tag,Parent,0,Original!)
		IF IsValid(w_captura_pedidos) THEN
					w_captura_pedidos.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_PROFORMAS'
//		wf_set_panel_visible("PAN_ACC_EDICION", True)
//		wf_set_panel_visible("PAN_ACC_DOC", True)
		OpenSheetWithParm(w_captura_proformas_productos_no_creados,ls_tag,Parent,0, Original!)
		IF IsValid(w_captura_proformas_productos_no_creados) THEN
					w_captura_proformas_productos_no_creados.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_ENTRADA_MERCANCIA'
//		wf_set_panel_visible("PAN_ACCIONES_CAT1", True)
		if str.contabiliza = 0 then
			OpenSheet(w_entrada,Parent,0, Original!)
		else
			OpenSheet(w_entrada_arriba,Parent,0, Original!)
			IF IsValid(w_entrada_arriba) THEN
					w_entrada_arriba.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
			parent.Post Event ue_evaluar_panel_acciones()			
		end if
	Case 'BTN_ORDEN_COMPRA'	
//		wf_set_panel_visible("PAN_ACCIONES_CAT1", True)
		OpenSheetWithParm(w_orden_compra,ls_tag,Parent,0, Original!)
		IF IsValid(w_orden_compra) THEN
					w_orden_compra.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
	Case 'BTN_FACT_PROV_TRANS'
		wf_set_panel_visible("PAN_ACCIONES_CAT1", True)
		//OpenSheet(w_transito,Parent,0, Original!)
		OpenSheet(w_cz_ma_transito,Parent,0, Original!)
	Case 'BTN_TRANSACCIONES'
		//wf_set_panel_visible("PAN_ACCIONES_CAT1", True)
		OpenSheetWithParm(w_transacciones,ls_tag,Parent,0, Original!)
		IF IsValid(w_transacciones) THEN
			w_transacciones.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_CARGOS_MORA'
		//wf_set_panel_visible("PAN_ACCIONES_CAT1", True)
		OpenSheetWithParm(w_generar_cargos_por_mora,ls_tag,Parent,0, Original!)	
		IF IsValid(w_generar_cargos_por_mora) THEN
			w_generar_cargos_por_mora.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_AJUSTES_INV'
		 
		if str.contabiliza = 0 then
			OpenSheetwithparm(w_ajustes,ls_tag,Parent,0, Original!)
			IF IsValid(w_ajustes) THEN
					w_ajustes.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF			
		else
			OpenSheetwithparm(w_ajustes_costeando,ls_tag,Parent,0, Original!)
			IF IsValid(w_ajustes_costeando) THEN
					w_ajustes_costeando.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF				
		end if
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_NCR','BTN_INV_NCR' 
		OpenSheetWithParm(w_captura_notas_credito,ls_tag,Parent,0, Original!)
		IF IsValid(w_captura_notas_credito) THEN
					w_captura_notas_credito.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF	
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_CAJA'		 
		 OpenSheetWithParm(w_caja_menuda_transito,ls_tag,Parent,0, Original!)
		IF IsValid(w_caja_menuda_transito) THEN
					w_caja_menuda_transito.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF	
		parent.Post Event ue_evaluar_panel_acciones()		 
	Case 'BTN_AJUSTE_CAJA'	 
		 OpenSheetWithParm(w_ajustes_caja,ls_tag,Parent,0, Original!)
		IF IsValid(w_ajustes_caja) THEN
					w_ajustes_caja.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF	
		parent.Post Event ue_evaluar_panel_acciones()		 
	Case 'BTN_BANCARIAS'		 
		 	OpenSheetWithParm(w_transacciones_banco,ls_tag,Parent,0, Original!)
		IF IsValid(w_transacciones_banco) THEN
					w_transacciones_banco.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF	
		parent.Post Event ue_evaluar_panel_acciones()				
	Case 'BTN_DEPOSITOS_BANCARIOS'		 
		OpenSheetWithParm(w_captura_depositos,ls_tag,Parent,0, Original!)	
		IF IsValid(w_captura_depositos) THEN
					w_captura_depositos.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF	
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_COMP_DIARIOS'		 
			OpenSheetWithParm(w_transacciones_conta,ls_tag,Parent,0, Original!)
		IF IsValid(w_transacciones_conta) THEN
					w_transacciones_conta.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF	
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_TRANS_PROVEEDORES'		 
		OpenSheetWithParm(w_transacciones_cxp,ls_tag,Parent,0, Original!)
		IF IsValid(w_transacciones_cxp) THEN
					w_transacciones_cxp.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		
	Case 'BTN_CONS_PRODUCTOS'
//    		window				lw_child
		lstr_datawindow.datawindow = "dw_co_fa_consulta_existencias_elbros" //dw_co_fa_consulta_factura
		lstr_datawindow.tag = ls_tag
		//OpenSheetWithParm(lw_child, lstr_datawindow,'w_fa_co_consulta_existencia', Parent,0,Original!)			
			OpenSheetWithParm(w_fa_co_consulta_existencia,lstr_datawindow,Parent,0, Original!)
			IF IsValid(w_fa_co_consulta_existencia) THEN
					w_fa_co_consulta_existencia.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
			parent.Post Event ue_evaluar_panel_acciones()		
	Case 'BTN_CONS_KARDEX'
				Window lw_child_v				
		str_kardex  str_opcion
		
			str_opcion.opcion_menu = 'MCP'
			str_opcion.opcion_ventana    = 'P'
			str_opcion.dwpantalla     = 'dw_in_mcp_prod_kard_1'
			if str.contabiliza = 0 then
				str_opcion.dwreporte      = 'dw_in_mcp_prod_kard_2'
			else
				str_opcion.dwreporte      = 'dw_in_mcp_prod_kard_2_arriba'
			end if
			str_opcion.titulo_ventana = 'Movimientos de Productos (Kardex) '
			str_opcion.kproducto=''
			str_opcion.tag = ls_tag
			if isvalid(w_in_movi_prod_kardex) then
				w_in_movi_prod_kardex.bringtotop = true
				w_in_movi_prod_kardex.setredraw(true)
			else
				OpenSheetWithParm(w_in_movi_prod_kardex,str_opcion,Parent,0,Original!)		
				IF IsValid(w_in_movi_prod_kardex) THEN
					w_in_movi_prod_kardex.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
				END IF
				parent.Post Event ue_evaluar_panel_acciones()				
			end if
//			OpenSheetWithParm(lw_child_v,str_opcion,"w_in_movi_prod_kardex",str.frame,2,Original!)	
	Case 'BTN_CONS_RESERVADOS_REF'
		lstr_datawindow.datawindow = "dw_fa_rep_reserva_existencia_new"
		lstr_datawindow.tag = ls_tag
		OpenSheetWithParm(w_disponibles,lstr_datawindow, Parent,0, Original!)
		IF IsValid(w_disponibles) THEN
					w_disponibles.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_CONS_FACTURAS'
		w_facturas_actualizadas	lw_
		opensheetwithparm(lw_,ls_tag,Parent,0,Original!)
		IF IsValid(lw_) THEN
					lw_.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
    Case "BTN_CONS_HIST_VENTAS_CLI"
    opensheetwithparm(w_historial_cliente,ls_tag,Parent,0,Original!)	
		IF IsValid(w_historial_cliente) THEN
					w_historial_cliente.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()	
    Case "BTN_CONS_EST_CTA_CLI"
       	SetPointer(HourGlass!)
		str_cc_formatos str_formato1
		str_formato1.tipo_bd = Pos(SQLCA.DBMS, "SQL Server")//0 sql
		str_formato1.tag = ls_tag
		Opensheetwithparm(w_estadocuenta,str_formato1,Parent,0,original!)
		IF IsValid(w_estadocuenta) THEN
					w_estadocuenta.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()	
    Case "BTN_CONS_TX_CLI"
      	w_consulta_transacciones	lw_2
		opensheetwithparm(lw_2,ls_tag,Parent,0,Original!)	
		IF IsValid(lw_2) THEN
				lw_2.Tag = ls_tag
				gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case "BTN_CONS_EST_CTA_PROV"
		str_cc_rangofecha str_formato2
		Opensheetwithparm(w_estado_cta_cxp,ls_tag,Parent,0,original!)	
		IF IsValid(w_estado_cta_cxp) THEN
				w_estado_cta_cxp.Tag = ls_tag
				gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
	Case "BTN_CONS_TX_PROV"
		w_consulta_transacciones_cxp	lw_3
		opensheetwithparm(lw_3,ls_tag,Parent,0,Original!)
		IF IsValid(lw_3) THEN
				lw_3.Tag = ls_tag
				gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_CONS_CONCIL_BANCARIA'
		OpenSheetwithparm(w_conciliacion_bancaria,ls_tag,Parent,0, Original!)
		IF IsValid(w_conciliacion_bancaria) THEN
				w_conciliacion_bancaria.Tag = ls_tag
				gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_CONS_FACT_DETALLE'
		w_fa_co_facturas_cab_det_99	lw_fac
		opensheetwithparm(lw_fac,ls_tag,Parent,0,Original!)
		IF IsValid(lw_fac) THEN
					lw_fac.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_CONS_EXISTENCIAS'
		lstr_datawindow.tipo_formato = "W=2935 H=1102 Y=800 Wd=2721 Sy=1106"
		lstr_datawindow.tag = ls_tag
		if w_hs_frame.str_para.utiliza_decimales = 1 then
				lstr_datawindow.datawindow = "dw_co_fa_consulta_existencias_venta_te" //dw_co_fa_consulta_factura
		else
				lstr_datawindow.datawindow = "dw_co_fa_consulta_existencias_venta" //dw_co_fa_consulta_factura
		end if
		OpenSheetWithParm(w_fa_co_consulta_existencia, lstr_datawindow, Parent,0,Original!)
		IF IsValid(w_fa_co_consulta_existencia) THEN
					w_fa_co_consulta_existencia.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_CONS_EXISTENCIAS_ESP'
		lstr_datawindow.tipo_formato = "W=2935 H=1102 Y=800 Wd=2721 Sy=1106"
		lstr_datawindow.tag = ls_tag
		if w_hs_frame.str_para.utiliza_decimales = 1 then
				lstr_datawindow.datawindow = "dw_co_fa_consulta_existencias_precio_te" //dw_co_fa_consulta_factura
		else
				lstr_datawindow.datawindow = "dw_co_fa_consulta_existencias_precio" //dw_co_fa_consulta_factura
		end if
		OpenSheetWithParm(w_fa_co_consulta_existencia, lstr_datawindow, Parent,0,Original!)	
		IF IsValid(w_fa_co_consulta_existencia) THEN
					w_fa_co_consulta_existencia.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		
		parent.Post Event ue_evaluar_panel_acciones()		
    Case "BTN_MANT_CLIENTES"		 
        OpenSheetWithParm(w_mant_clientes,ls_tag, Parent, 0, Original!)
			IF IsValid(w_mant_clientes) THEN
					w_mant_clientes.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
			parent.Post Event ue_evaluar_panel_acciones()		  
    Case "BTN_MANT_PRODUCTOS"        
//		  str_kardex  str_opciones
			OpenSheetwithparm(w_productos,ls_tag,Parent,0, Original!)
			IF IsValid(w_productos) THEN
					w_productos.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
			parent.Post Event ue_evaluar_panel_acciones()		  
    Case "BTN_MANT_PROVEEDORES"
      	OpenSheetWithParm(w_mant_proveedores,ls_tag,Parent,0, Original!)
			IF IsValid(w_mant_proveedores) THEN
					w_mant_proveedores.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
			parent.Post Event ue_evaluar_panel_acciones()		
	Case "BTN_MANT_PARAM_INV"
			Parent.setredraw(false)
		OpenSheetWithParm(w_parametros_entradas,ls_tag,Parent,0, Original!)
			IF IsValid(w_parametros_entradas) THEN
					w_parametros_entradas.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
			parent.Post Event ue_evaluar_panel_acciones()			
	Case "BTN_MANT_PLAN_CTAS"
		OpenSheetWithParm(w_plan_de_cuentas,ls_tag,Parent,0, Original!)
		IF IsValid(w_plan_de_cuentas) THEN
					w_plan_de_cuentas.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case "BTN_MANT_DIRECTORIO"
		OpenSheetWithParm(w_directorio_telefonico,ls_tag,Parent,0, Layered!)
		IF IsValid(w_directorio_telefonico) THEN
					w_directorio_telefonico.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
	Case "BTN_MANT_FOTOS"
		OpenSheetWithParm(w_fa_co_fotos_asig,ls_tag,Parent,0, Original!)
		IF IsValid(w_fa_co_fotos_asig) THEN
					w_fa_co_fotos_asig.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
	Case "BTN_MANT_PARAM"
		OpenSheetWithParm(w_colores,ls_tag,Parent,0, Original!)
		IF IsValid(w_colores) THEN
					w_colores.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_MANT_PARAM_GEN'
		OpenSheetWithParm(w_parametros_generales,ls_tag,Parent,0, Original!)
		IF IsValid(w_parametros_generales) THEN
					w_parametros_generales.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_MANT_PARAM_VTA'
		OpenSheetWithParm(w_parametros_salidas,ls_tag,Parent,0, Original!)
		IF IsValid(w_parametros_salidas) THEN
					w_parametros_salidas.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_MANT_USUARIOS'
			OpenSheetWithParm(w_usuarios,ls_tag,Parent,0, Original!)
			IF IsValid(w_usuarios) THEN
					w_usuarios.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
			parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_REP_VENTAS'
		OpenSheet(w_reportes_ventas,Parent,0, Original!)
	Case 'BTN_REP_TOP_PROD'
		OpenSheet(w_reporte_mas_vendidos, Parent,0, Original!) 
	Case 'BTN_REP_SALDOS_CLI'
		OpenSheet(w_reporte_clientes,Parent,0, Original!)
	Case 'BTN_REP_TX_CLI'
			OpenSheet(w_cc_ranf_cobros,Parent,0,Original!)
	Case 'BTN_REP_ANT_SALDOS'					
		str_rangofecha lstr_rangfech		
		opensheetWithParm(w_cc_ranf_antig,lstr_rangfech,Parent,0,Original!)	
	Case 'BTN_REP_INVENTARIOS'		
		OpenSheet(w_reporte_inventario,Parent,0, Layered!)
	Case 'BTN_REP_ROT_INV'
		OpenSheet(w_rotacion_del_inventario, Parent,0, Layered!) 
	Case 'BTN_REP_ANT_INV'
		OpenSheet(w_reporte_antiguedad_inventario, Parent,0, Layered!) 
	Case 'BTN_REP_MOVIMIENTOS'
		OpenSheet(w_productos_sin_movimiento, Parent,0, Layered!) 
	Case 'BTN_REP_CATALOGOS'
		OpenSheet(w_catalogos, Parent,0, Layered!) 
	Case 'BTN_REP_SUGERIDO_COMP'
		OpenSheet(w_sugerido_de_compras, Parent,0, Layered!) 
	Case 'BTN_REP_ORDENES'
			OpenSheet(w_reporte_ordenes, Parent,0, Original!) 
	Case 'BTN_REP_ENTRADAS'
		OpenSheet(w_reporte_entradas, Parent,0, Original!) //Entrada de Trafico
	Case 'BTN_REP_TRANSFERENCIAS'
		OpenSheet(w_reporte_transferencias, Parent,0, Original!) 
	Case 'BTN_REP_AJUSTES'
		OpenSheet(w_reporte_ajustes, Parent,0, Original!) 
	Case 'BTN_CONT_MAYOR_GRAL'
//		wf_set_panel_visible("PAN_ACCIONES_CAT5", True)
		OpenSheetWithParm(w_reporte_mayor_general,ls_tag,Parent,0, Original!)
		IF IsValid(w_reporte_mayor_general) THEN
					w_reporte_mayor_general.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
	Case 'BTN_CONT_BALANCE_PRUEBA'
//		wf_set_panel_visible("PAN_ACCIONES_CAT5", True)
		OpenSheetWithParm(w_reporte_balance_de_prueba,ls_tag,Parent,0, Layered!)
		IF IsValid(w_reporte_balance_de_prueba) THEN
					w_reporte_balance_de_prueba.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
	Case 'BTN_CONT_AUX_CUENTAS'
//		wf_set_panel_visible("PAN_ACCIONES_CAT5", True)		
		OpenSheetWithParm(w_reporte_auxiliares,ls_tag,Parent,0, Original!)
		IF IsValid(w_reporte_auxiliares) THEN
					w_reporte_auxiliares.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_CONT_ESTADOS_FIN'
//		wf_set_panel_visible("PAN_ACCIONES_CAT5", True)
		OpenSheetWithParm(w_reporte_estados_financieros,ls_tag,Parent,0, Layered!)
		IF IsValid(w_reporte_estados_financieros) THEN
					w_reporte_estados_financieros.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()					
	Case 'BTN_CONT_HIST_CUENTAS'
//		wf_set_panel_visible("PAN_ACCIONES_CAT5", True)
		OpenSheetWithParm(w_reporte_historico_cuentas,ls_tag,Parent,0, Original!)
		IF IsValid(w_reporte_historico_cuentas) THEN
					w_reporte_historico_cuentas.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_CONT_TX_BANCARIAS'
//		wf_set_panel_visible("PAN_ACCIONES_CAT5", True)
//		str_cc_formatos lstr_sec
		w_reporte_transacciones_bco 	lw_4
		OpensheetWithParm(lw_4,ls_tag,Parent,0,Original!)
		IF IsValid(lw_4) THEN
					lw_4.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
	Case 'BTN_CONT_TARJETA_VISA'
//		wf_set_panel_visible("PAN_ACCIONES_CAT5", True)
		OpenSheetWithParm(w_ventas_resumen,ls_tag,Parent,0,Original!)
		IF IsValid(w_ventas_resumen) THEN
					w_ventas_resumen.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_CONT_MORA_PROV'
//		wf_set_panel_visible("PAN_ACCIONES_CAT5", True)
		OpenSheetWithParm(w_antiguedad_cxp,ls_tag,Parent,0, Original!) //w_movimiento_metal
		IF IsValid(w_antiguedad_cxp) THEN
					w_antiguedad_cxp.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
	Case 'BTN_CONT_SALDOS_PROV'
//		wf_set_panel_visible("PAN_ACCIONES_CAT5", True)
		OpenSheetWithParm(w_reporte_proveedores,ls_tag,Parent,0, Original!)
		IF IsValid(w_reporte_proveedores) THEN
					w_reporte_proveedores.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
	Case 'BTN_CONT_TX_PROV'
//		wf_set_panel_visible("PAN_ACCIONES_CAT5", True)
		OpenSheetWithParm(w_rep_transacciones_cxp,ls_tag,Parent,0, Original!)
		IF IsValid(w_rep_transacciones_cxp) THEN
					w_rep_transacciones_cxp.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()			
	Case "BTN_DEV_CAPTURA"	   
//    parent.wf_set_panel_visible("PAN_ACCIONES_CAT5", True) 
    	OpenSheetWithParm(w_fa_man_devolucion, ls_tag,parent, 0, Original!)    
    	IF IsValid(w_fa_man_devolucion) THEN
			w_fa_man_devolucion.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()
	Case "BTN_DEV_MODIFICA"    
    	OpenSheetWithParm(w_fa_man_modi_devolucion,ls_tag,parent, 0, Original!)
    	IF IsValid(w_fa_man_modi_devolucion) THEN
			w_fa_man_modi_devolucion.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()
	Case "BTN_CONS_ARANCELES"		 
		Window lw_aranceles
		str_kardex  str_opcion_arancel
		str_opcion_arancel.opcion_menu = 'CAR'
		str_opcion_arancel.titulo_ventana = '(IN) Consulta de Arancel  '
		str_opcion_arancel.dwinforme_1 = 'in_dw_cod_arancel'
		str_opcion_arancel.dwinforme_2 = 'in_dw_lis_cod_arancel'
		str_opcion_arancel.tag = ls_tag
		Parent.SetRedraw(false)
		OpenSheetWithParm(lw_aranceles,str_opcion_arancel,"w_in_cod_trans_gen",Parent,11,original!)
    	IF IsValid(lw_aranceles) THEN
			lw_aranceles.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		
		Parent.SetRedraw(TRUE)
	Case 'BTN_INV_CONS_ENTRADAS'
    	OpenSheetWithParm(w_in_con_entrada,ls_tag,parent, 0, Original!)
    	IF IsValid(w_in_con_entrada) THEN
			w_in_con_entrada.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF
		parent.Post Event ue_evaluar_panel_acciones()		
	Case 'BTN_PROC_PASE_CONTAB'
		wf_set_panel_visible("PAN_ACC_EDICION", False)
		wf_set_panel_visible("PAN_ACC_DOC", False)
 		OpenSheet(w_fa_man_pase_a_conta, parent, 0, Original!)    
    	parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_PROC_LISTA_EMPAQUE'
		str_formato.reporte_o_para ='CAP'
		str_formato.tipo_formato   ='LEM'	//Formato de Lista de Empaque
		str_formato.cod_formato		='LEMPQ'	//Captura de Lista de Empaque
		str_formato.tag = ls_tag
		wf_selec_formato(li_existe,lb_aceptar,str_formato.tipo_formato,str_formato.cod_formato)

		If lb_aceptar = false then
				LockWindowUpdate(0)
				return
		end if

		If li_existe <= 0 then
				LockWindowUpdate(0)
				mensaje("Atención ","El formato del documento no ha sido configurado, por favor contacte al personal de soporte técnico o a su programador..gracias.. !!","")
				return
		end if
		Parent.SetRedraw ( false )

		If li_existe > 1 then
				OpenSheetWithParm(w_fa_man_selec_formatos, str_formato, str.frame,9,Original!)
    			IF IsValid(w_fa_man_selec_formatos) THEN
					w_fa_man_selec_formatos.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
				END IF				
		else
				OpenSheetWithParm(w_fa_man_packing_list,str_formato, str.frame,9, Layered!)		
    			IF IsValid(w_fa_man_packing_list) THEN
					w_fa_man_packing_list.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
				END IF				
		end If

		Parent.SetRedraw ( True )
		
	Case 'BTN_PROC_CAMBIAR_TIPO'
		Parent.SetRedraw ( false )
		OpenSheetWithParm(w_fa_change_key,ls_tag,Parent, 0, Original!)
    	IF IsValid(w_fa_change_key) THEN
			w_fa_change_key.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw ( True )
	Case 'BTN_PROC_PEDIDOS_CAMBIO'
		Parent.SetRedraw ( false )
		OpenSheetWithParm(w_fa_change_key_pedido,ls_tag,Parent, 0, Original!)
    	IF IsValid(w_fa_change_key_pedido) THEN
			w_fa_change_key_pedido.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw ( True )
	Case "BTN_ACCION_INSERTAR"
        lw_activa = parent.GetActiveSheet()
        If IsValid(lw_activa) Then lw_activa.DYNAMIC TriggerEvent("ue_adicionar")

    Case "BTN_ACCION_GRABAR"
        lw_activa = parent.GetActiveSheet()
        If IsValid(lw_activa) Then lw_activa.DYNAMIC TriggerEvent("ue_aceptar")

    Case "BTN_ACCION_ELIMINAR"
        lw_activa = parent.GetActiveSheet()
        If IsValid(lw_activa) Then lw_activa.DYNAMIC TriggerEvent("ue_eliminar")

    Case "BTN_ACCION_IMPRIMIR"
        lw_activa = parent.GetActiveSheet()
        If IsValid(lw_activa) Then lw_activa.DYNAMIC TriggerEvent("ue_imprimir")

    Case "BTN_ACCION_GUARDAR_COMO"
        lw_activa = parent.GetActiveSheet()
        If IsValid(lw_activa) Then lw_activa.DYNAMIC TriggerEvent("ue_guardar_como")

    Case "BTN_ACCION_VISTA_PRELIMINAR"
        lw_activa = parent.GetActiveSheet()
        If IsValid(lw_activa) Then lw_activa.DYNAMIC TriggerEvent("ue_vista")

    Case "BTN_ACCION_APROBAR_PEDIDO"
        lw_activa = parent.GetActiveSheet()
        If IsValid(lw_activa) Then
            If Lower(lw_activa.ClassName()) = "w_captura_pedidos" Then lw_activa.TriggerEvent("ue_aprobar_pedido")
        End If

    Case "BTN_ACCION_CERRAR"
       lw_activa = parent.GetActiveSheet()
        If IsValid(lw_activa) Then
            Close(lw_activa) // Disparará el Close de la ventana y su Post Event
        End If
		  // --- SUB-OPCIONES DE PROCESOS PENDIENTES ---
	 Case 'BTN_PROC_COPIAR_PROFORMA'
		 Parent.SetRedraw ( false )
		 OpenSheetWithParm(w_fa_copia_identica_fapepro,ls_tag,Parent, 0, Original!)
		IF IsValid(w_fa_copia_identica_fapepro) THEN
			w_fa_copia_identica_fapepro.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		 
		 Parent.SetRedraw ( True )
	 Case 'BTN_PROC_MODIF_DET_FACT'
		 Parent.SetRedraw ( false )
		 OpenSheet(w_fa_ma_modificar_detalle,Parent, 0,Layered! )
		 Parent.SetRedraw ( True )
	 Case 'BTN_PROC_SEPARAR_REFS'
		Parent.SetRedraw ( false )
		OpenSheetWithParm(w_fa_man_separar_futuros,ls_tag,Parent, 0, Original!)
		IF IsValid(w_fa_man_separar_futuros) THEN
			w_fa_man_separar_futuros.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw ( True )
    Case "BTN_INV_CAMBIO_COD_ERRADO"
		Parent.SetRedraw ( false )
		OpenSheetWithParm(w_in_ma_cambiar_codigo,ls_tag,Parent, 0, Original!)
		IF IsValid(w_in_ma_cambiar_codigo) THEN
			w_in_ma_cambiar_codigo.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw ( True )
	Case 'BTN_INV_CAMBIO_UM'
		Parent.SetRedraw ( false )
		OpenSheetWithParm(w_in_ma_cambiar_unidad,ls_tag,Parent, 0, Original!)
		IF IsValid(w_in_ma_cambiar_unidad) THEN
			w_in_ma_cambiar_unidad.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw ( True )	
	Case 'BTN_CONS_SALDOS_BANCARIOS'
		Parent.SetRedraw ( false )
		OpenSheetWithParm(w_reporte_cuentas_bancarias,ls_tag,Parent, 0, Original!)
		IF IsValid(w_reporte_cuentas_bancarias) THEN
			w_reporte_cuentas_bancarias.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw ( True )
	Case 'BTN_CONS_COMP_DIARIOS'
		Parent.SetRedraw ( false )
		OpenSheetWithParm(w_consulta_transacciones_conta,ls_tag,Parent, 0, Original!)
		IF IsValid(w_consulta_transacciones_conta) THEN
			w_consulta_transacciones_conta.Tag = ls_tag
			gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw ( True )		
    Case "BTN_PEND_ACT_CLIENTES"
//        OpenSheet(w_proc_act_clientes, parent, 0, Layered!)
//        parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PEND_ACT_INVENTARIO"
//        OpenSheet(w_proc_act_inventario, parent, 0, Layered!)
//        parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PEND_ACT_FACTURAS"
//        OpenSheet(w_proc_act_facturas, parent, 0, Layered!)
//        parent.Post Event ue_evaluar_panel_acciones()
End Choose

//Acciones
//If Pos(ls_tag, "BTN_ACCION_GRABAR") > 0 Then
//    lw_activa.TriggerEvent("ue_aceptar")
//ElseIf Pos(ls_tag, "BTN_ACCION_INSERTAR") > 0 Then
//    lw_activa.TriggerEvent("ue_adicionar")
//ElseIf Pos(ls_tag, "BTN_ACCION_ELIMINAR") > 0 Then
//    lw_activa.TriggerEvent("ue_eliminar")
//ElseIf Pos(ls_tag, "BTN_ACCION_GUARDAR_COMO") > 0 Then 
//    lw_activa.TriggerEvent("ue_save_as") 
//ElseIf Pos(ls_tag, "BTN_ACCION_VISTA_PRELIMINAR") > 0 Then 
//    lw_activa.TriggerEvent("ue_vista") 
//ElseIf Pos(ls_tag, "BTN_ACCION_IMPRIMIR") > 0 Then 
//    lw_activa.TriggerEvent("ue_imprimir") 
//ElseIf Pos(ls_tag, "BTN_ACCION_CERRAR") > 0 Then 
//    close(lw_activa)
//End If
LockWindowUpdate(0)
end event

event ue_appmenu_click(long itemhandle, long index, long subindex);//// Evento ue_appmenu_click(long itemhandle, long index, long subindex) en w_hs_frame
//RibbonApplicationButtonItem lr_appbtn
//RibbonApplicationMenu lr_appmenu
//RibbonMenuItem lr_item
//Long ll_rc

//// 1. Obtener la referencia al ApplicationButton y a su Menu
//ll_rc = rbb_1.GetApplicationButton(lr_appbtn)
//If ll_rc <> 1 Then Return

//ll_rc = lr_appbtn.GetMenu(lr_appmenu)
//If ll_rc <> 1 Then Return

//// 2. Extraer el item presionado según el índice recibido
//If subindex = 0 Then
//    ll_rc = lr_appmenu.GetMasterItem(index, lr_item)
//Else
//    // Si proviene de un submenú (ej. Cerrar Sesión dentro de Cuenta)
//    ll_rc = lr_appmenu.GetMasterItem(index, subindex, lr_item)
//End If

//If ll_rc <> 1 Then Return

//// 3. Evaluar el Tag
//Choose Case Lower(Trim(lr_item.Tag))
//    Case "signout"
//        MessageBox("HymSoft", "Cerrar sesión de usuario")

//    Case "options"
//       // OpenSheet(w_opciones, This, 0, Original!)

//    Case "about app"
//        //Open(w_acerca_de)
//	Case "close"
//		Parent.postevent('ue_salir')
//End Choose
end event

event ue_menu_click(long al_handle, long al_index, long al_subindex);// ==============================================================================
// Evento: ue_menu_click(long al_handle, long al_index, long al_subindex) en rbb_1
// ==============================================================================
RibbonSmallButtonItem lr_small
RibbonLargeButtonItem lr_large
RibbonMenu lr_menu
RibbonMenuItem lr_item
String ls_tag
Integer li_rc
str_fa_carg_ped str_pedi
window lw_activa
String ls_activa,ls_pedid

// 1. Obtener el botón padre (SmallButton o LargeButton) dueño del menú desplegable
If this.GetSmallButton(al_handle, lr_small) = 1 Then
    li_rc = lr_small.GetMenu(lr_menu)
ElseIf this.GetLargeButton(al_handle, lr_large) = 1 Then
    li_rc = lr_large.GetMenu(lr_menu)
End If

If li_rc <> 1 Then Return

// 2. Extraer el Item clickeado desde el objeto RibbonMenu usando su índice
If al_subindex > 0 Then
    li_rc = lr_menu.GetItem(al_index, al_subindex, lr_item)
Else
    li_rc = lr_menu.GetItem(al_index, lr_item)
End If

If li_rc <> 1 Then Return

// 3. Leer el Tag configurado en el XML
ls_tag = Trim(lr_item.Tag)
If IsNull(ls_tag) Or ls_tag = "" Then Return

 
//MessageBox("Menú Clickeado", "Tag capturado: " + ls_tag)
Boolean lb_ver, lb_ejec

IF Left(Upper(Trim(ls_tag)), 11) <> "BTN_ACCION_" THEN
	IF NOT gnv_seg.of_get_permiso(ls_tag, lb_ver, lb_ejec) OR NOT lb_ejec THEN
		MessageBox("Acceso Denegado", "No cuenta con permisos para ejecutar esta opción.", StopSign!)
		RETURN
	END IF
END IF
 
Choose Case ls_tag	
	// Reportes
	Case 'BTN_REP_PED_APROBADOS'
 			ls_pedid = "w_pedidos"
			lw_activa = str.frame.GetFirstSheet()
			IF IsValid(lw_activa) then
				ls_activa = lw_activa.Classname()	
				if ls_activa = ls_pedid THEN		
						str_pedi.pedido = w_pedidos.is_pedido
						str_pedi.ano    = w_pedidos.ii_ann
				else		
						str_pedi.pedido = ""
						str_pedi.ano = 0			
				end if		
			end if
			str_pedi.tag = ls_tag
			//OpenSheetWithParm ( w_fa_rep_packing_geren, str_pedi , parentwindow ,9,Original!)
//			wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", True)		
			OpenSheetWithParm ( w_fa_rep_aprobacion, str_pedi , Parent ,9,Original!)
			IF IsValid(w_fa_rep_aprobacion) THEN
					w_fa_rep_aprobacion.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
			parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_REP_LISTA_EMP_VERIF'
		str_pedi.tipo_formato   ='PIK'
		str_pedi.tag = ls_tag
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpenSheetWithParm ( w_fa_rep_picking_list, str_pedi , Parent ,9,Original!)
		IF IsValid(w_fa_rep_picking_list) THEN
					w_fa_rep_picking_list.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_REP_PED_REGISTRADOS'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)			
		OpensheetWithParm(w_fa_rep_pedidos_registrados,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_rep_pedidos_registrados) THEN
					w_fa_rep_pedidos_registrados.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF	
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_REP_PED_RESERVADOS'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpensheetWithParm(w_fa_rep_pedidos_pend,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_rep_pedidos_pend) THEN
					w_fa_rep_pedidos_pend.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_REP_PED_RES_TRANS_CONF'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpensheetWithParm(w_fa_rep_pedidos_pend_transito,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_rep_pedidos_pend_transito) THEN
					w_fa_rep_pedidos_pend_transito.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()		
	Case 'BTN_REP_PED_SIN_EMPAQUE'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpensheetWithParm(w_fa_rep_rango_pedido_sin_empaque,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_rep_rango_pedido_sin_empaque) THEN
					w_fa_rep_rango_pedido_sin_empaque.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()	
	Case 'BTN_REP_PROFORMAS_PEND'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpensheetWithParm(w_fa_rep_proformas_pend,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_rep_proformas_pend) THEN
					w_fa_rep_proformas_pend.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()	
	Case 'BTN_REP_MERC_AGOTADA'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpensheetWithParm(w_fa_rep_mercancia_agotada,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_rep_mercancia_agotada) THEN
					w_fa_rep_mercancia_agotada.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()	
	Case 'BTN_REP_MERC_AGOT_POR_PED'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpensheetWithParm(w_fa_rep_productos_agotados,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_rep_productos_agotados) THEN
					w_fa_rep_productos_agotados.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()		
	Case 'BTN_REP_VERIF_PED_VS_EMP'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpensheetWithParm(w_fa_rep_ped_vs_emp,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_rep_ped_vs_emp) THEN
					w_fa_rep_ped_vs_emp.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()
	Case 'BTN_REP_VENTAS_DIARIAS'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpensheetWithParm(w_fa_rep_factura_rango,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_rep_factura_rango) THEN
					w_fa_rep_factura_rango.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()	
	Case 'BTN_REP_PROD_RES_TRANSITO'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpensheetWithParm(w_fa_co_tran_pasa_fact,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_co_tran_pasa_fact) THEN
					w_fa_co_tran_pasa_fact.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF		
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()			
	Case 'BTN_REP_TIPO_FACTURAS'
		Parent.SetRedraw (false)
//		wf_set_panel_visible("PAN_ACC_EDICION", False)
//		wf_set_panel_visible("PAN_ACC_DOC", True)	
		OpensheetWithParm(w_fa_reporte_de_tipo_de_factura,ls_tag,Parent,9,Original!)
		IF IsValid(w_fa_reporte_de_tipo_de_factura) THEN
					w_fa_reporte_de_tipo_de_factura.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
		END IF			
		Parent.SetRedraw (true)
		parent.Post Event ue_evaluar_panel_acciones()			
    // --- PROCESOS PENDIENTES ---
    Case "BTN_PEND_REACTIVAR_FACT"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", False)		 
        OpenSheetWithParm(w_fa_man_reactiva_clien,ls_tag, parent, 0, Layered!)
		  IF IsValid(w_fa_man_reactiva_clien) THEN
					w_fa_man_reactiva_clien.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
       parent.Post Event ue_evaluar_panel_acciones()
    Case "BTN_PEND_ACT_CLIENTES"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", False)		 
        OpenSheetWithParm(w_fa_man_actualiza_clien,ls_tag, parent, 0, Layered!)
		  IF IsValid(w_fa_man_actualiza_clien) THEN
					w_fa_man_actualiza_clien.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
        parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PEND_ACT_INVENTARIO"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", False)		 
        	OpenSheetWithparm(w_fa_man_actualiza_inventario,ls_tag, parent, 0, Layered!)
		  	IF IsValid(w_fa_man_actualiza_inventario) THEN
					w_fa_man_actualiza_inventario.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
        parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PEND_ACT_FACTURAS"
//		 wf_set_panel_visible("PAN_ACC_EDICION", False)
//		 wf_set_panel_visible("PAN_ACC_DOC", False)		 
      	 OpenSheetWithParm(w_fa_man_actualiza_facturas,ls_tag, parent, 0, Layered!)
		  	IF IsValid(w_fa_man_actualiza_facturas) THEN
					w_fa_man_actualiza_facturas.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF		 
       	parent.Post Event ue_evaluar_panel_acciones()

    // --- PASES ---
    Case "BTN_PASE_PROF_A_PED_COMP"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", true)
			OpenSheetWithParm(w_fa_co_prof_pasa_ped_directo,ls_tag, parent, 0, Layered!)
		  	IF IsValid(w_fa_co_prof_pasa_ped_directo) THEN
					w_fa_co_prof_pasa_ped_directo.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF			 
       	parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PASE_PROF_A_PED"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", False)
			OpenSheetWithParm(w_fa_co_prof_pasa_ped, ls_tag,parent, 0, Layered!)
		  	IF IsValid(w_fa_co_prof_pasa_ped) THEN
					w_fa_co_prof_pasa_ped.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF				 
        	parent.Post Event ue_evaluar_panel_acciones()
    Case "BTN_PASE_PED_A_FACT"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", False)
			OpenSheetWithParm(w_fa_co_ped_pasa_fact,ls_tag, parent, 0, Layered!)
		  	IF IsValid(w_fa_co_ped_pasa_fact) THEN
					w_fa_co_ped_pasa_fact.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF			
	      parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PASE_PED_A_FACT_COMP"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", False)

			OpenSheetWithParm(w_fa_co_ped_pasa_fact_directo,ls_tag, parent, 0, Original!)
		  	IF IsValid(w_fa_co_ped_pasa_fact_directo) THEN
					w_fa_co_ped_pasa_fact_directo.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF			  
	      parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PASE_LISTA_A_FACT"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", False)		 
        OpenSheetWithParm(w_fa_co_pak_pase_fact,ls_tag, parent, 0, Original!)
		  	IF IsValid(w_fa_co_pak_pase_fact) THEN
					w_fa_co_pak_pase_fact.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF		  
        parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PASE_ADICIONALES"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", False)
        OpenSheetWithParm(w_fa_co_adicionar_pase_cb,ls_tag, parent, 0, Layered!)
		  	IF IsValid(w_fa_co_adicionar_pase_cb) THEN
					w_fa_co_adicionar_pase_cb.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF		  
        parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PASE_PROF_A_PED_FUT"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", False)
   		OpenSheetWithParm(w_fa_co_prof_pasa_ped_futuro,ls_tag, parent, 0, Layered!)
			IF IsValid(w_fa_co_prof_pasa_ped_futuro) THEN
					w_fa_co_prof_pasa_ped_futuro.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
   		parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PASE_PED_FUT_A_PROF"
//		 	wf_set_panel_visible("PAN_ACC_EDICION", False)
//			wf_set_panel_visible("PAN_ACC_DOC", False)
			OpenSheetWithParm(w_fa_co_ped_pasa_prof,ls_tag, parent, 0, Layered!)
			IF IsValid(w_fa_co_ped_pasa_prof) THEN
					w_fa_co_ped_pasa_prof.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF			
        parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PASE_PED_ZIZHAKET"
//				wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
			  OpenSheetWithParm(w_fa_man_pasar_facturas,ls_tag, parent, 0, Layered!)
			IF IsValid(w_fa_man_pasar_facturas) THEN
					w_fa_man_pasar_facturas.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF			  
	        parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_PASE_FACT_ZIZHAKET"
//		 		wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
			  	OpenSheetWithParm(w_fa_man_pasar_facturas_a_empresa,ls_tag, parent, 0, Layered!)
				IF IsValid(w_fa_man_pasar_facturas_a_empresa) THEN
					w_fa_man_pasar_facturas_a_empresa.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
				END IF	
	        	parent.Post Event ue_evaluar_panel_acciones()

    // --- ESPECIALES ---  
    Case "BTN_ESP_REST_PASE_PROF"			
//		 		wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
				OpenSheetWithParm(w_fa_man_restaurar_pase_prof,ls_tag, parent, 0, Layered!)
				IF IsValid(w_fa_man_restaurar_pase_prof) THEN
					w_fa_man_restaurar_pase_prof.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
				END IF					
	        	parent.Post Event ue_evaluar_panel_acciones()
    Case "BTN_ESP_REST_PASE_PED"
//				wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
				OpenSheetWithParm(w_fa_man_restaurar_pase,ls_tag,  parent, 0, Layered!)
				IF IsValid(w_fa_man_restaurar_pase) THEN
					w_fa_man_restaurar_pase.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
				END IF				
	        	parent.Post Event ue_evaluar_panel_acciones()
    Case "BTN_ESP_PED_A_PASADO"		 
//		 		wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
				OpenSheetWithParm(w_fa_man_cambiar_a_pasado,ls_tag,parent, 0, Original!)
				IF IsValid(w_fa_man_cambiar_a_pasado) THEN
					w_fa_man_cambiar_a_pasado.Tag = ls_tag
					gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
				END IF				
	        	parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_ESP_ACTIVAR_FACT"
//				wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
				If wf_habilitar_factura() Then
//					wf_set_panel_visible("PAN_ACC_EDICION", False)
//					wf_set_panel_visible("PAN_ACC_DOC", False)
					OpenSheetWithParm(w_fa_habilitar_factura,ls_tag, parent, 0, Original!)
					IF IsValid(w_fa_habilitar_factura) THEN
						w_fa_habilitar_factura.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			 		END IF					
	        		parent.Post Event ue_evaluar_panel_acciones()
				Else
					Return
				End If
    Case "BTN_ESP_CAMBIAR_NUM_FACT" 
//		 		wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
				OpenSheet(w_fa_cambio_num_factura, parent, 0, Original!)
				IF IsValid(w_fa_cambio_num_factura) THEN
						w_fa_cambio_num_factura.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			 	END IF				
	        	parent.Post Event ue_evaluar_panel_acciones()
    Case "BTN_ESP_ACT_PESO_CUBIC" 
//				wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
				OpenSheetWithParm(w_fa_man_recalcula_factura,ls_tag, parent, 0, Original!)
				IF IsValid(w_fa_man_recalcula_factura) THEN
						w_fa_man_recalcula_factura.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			 	END IF					
	        	parent.Post Event ue_evaluar_panel_acciones()
    Case "BTN_ESP_ACT_PESO_CUBIC_PED" 
//				wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
				OpenSheetWithParm(w_fa_man_recalcula_pedido,ls_tag, parent, 0, Original!)
				IF IsValid(w_fa_man_recalcula_pedido) THEN
						w_fa_man_recalcula_pedido.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			 	END IF					
	        	parent.Post Event ue_evaluar_panel_acciones()

    Case "BTN_ESP_REST_LISTA_EMP" 
//				wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
				OpenSheetWithParm(w_fa_man_restaurar_lista_empaque,ls_tag, parent, 0, Original!)
				IF IsValid(w_fa_man_restaurar_lista_empaque) THEN
						w_fa_man_restaurar_lista_empaque.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			 	END IF					
	        	parent.Post Event ue_evaluar_panel_acciones()
    Case "BTN_ESP_CAMBIAR_RES_PED_FUT"		 
//				wf_set_panel_visible("PAN_ACC_EDICION", False)
//				wf_set_panel_visible("PAN_ACC_DOC", False)
				OpenSheetWithParm(w_fa_man_cambiar_de_oc_a_existencias,ls_tag, parent, 0, Original!)
				IF IsValid(w_fa_man_cambiar_de_oc_a_existencias) THEN
						w_fa_man_cambiar_de_oc_a_existencias.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			 	END IF					
	        	parent.Post Event ue_evaluar_panel_acciones()
		Case 'BTN_INV_AJ_EXIST_COSTO_PREL'			 
			OpenSheetWithParm(w_in_ajuste_exit_costo_previo,ls_tag,parent,0,original!)
			IF IsValid(w_in_ajuste_exit_costo_previo) THEN
						w_in_ajuste_exit_costo_previo.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF					
	      parent.Post Event ue_evaluar_panel_acciones()
		Case 'BTN_INV_AJ_EXIST_COSTO'
			OpenSheetWithParm(w_in_ajuste_exit_costo,ls_tag,parent,0,original!)
			IF IsValid(w_in_ajuste_exit_costo) THEN
						w_in_ajuste_exit_costo.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF					
	      parent.Post Event ue_evaluar_panel_acciones()
			 
		 Case 'BTN_INV_AJ_COSTOS'
			OpenSheetWithParm(w_in_ajuste_costos,ls_tag,parent,0,original!)
			IF IsValid(w_in_ajuste_costos) THEN
						w_in_ajuste_costos.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF					
	      parent.Post Event ue_evaluar_panel_acciones()		
			
		Case 'BTN_INV_AJ_PRECIOS'
			OpenSheetWithParm(w_in_ajuste_precios,ls_tag,parent,0,original!)
			IF IsValid(w_in_ajuste_precios) THEN
						w_in_ajuste_precios.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF					
	      parent.Post Event ue_evaluar_panel_acciones()	
		Case 'BTN_INV_AJ_ACT_COSTOS'
			OpenSheetWithParm(w_in_datos_costo,ls_tag,parent,0,original!)
			IF IsValid(w_in_datos_costo) THEN
						w_in_datos_costo.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF					
	      parent.Post Event ue_evaluar_panel_acciones()
		Case 'BTN_INV_AJ_GEN_PREL'
			OpenSheetWithParm(w_in_generacion_ajustes_previo,ls_tag,parent,0,original!)
			IF IsValid(w_in_generacion_ajustes_previo) THEN
						w_in_generacion_ajustes_previo.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF					
	      parent.Post Event ue_evaluar_panel_acciones()	
		Case 'BTN_INV_AJ_ACT_PREL'
			OpenSheetWithParm(w_in_actualizar_ajustes,ls_tag,parent,0,original!)
			IF IsValid(w_in_actualizar_ajustes) THEN
						w_in_actualizar_ajustes.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF
	      parent.Post Event ue_evaluar_panel_acciones()
		Case 'BTN_INV_AJ_GEN_AUTO'
			OpenSheetWithParm(w_in_generacion_ajustes,ls_tag,parent,0,original!)
			IF IsValid(w_in_generacion_ajustes) THEN
						w_in_generacion_ajustes.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF					
	      parent.Post Event ue_evaluar_panel_acciones()	
		Case 'BTN_REP_VENTAS'
			OpenSheetWithParm(w_reportes_ventas,ls_tag,Parent,0, Original!)
			IF IsValid(w_reportes_ventas) THEN
						w_reportes_ventas.Tag = ls_tag
						gnv_seg.of_aplicar_acciones_ventana(This, ls_tag)
			END IF					
	      parent.Post Event ue_evaluar_panel_acciones()			
End Choose
end event

