$PBExportHeader$w_main.srw
forward
global type w_main from window
end type
type cb_search from commandbutton within w_main
end type
type cb_add from commandbutton within w_main
end type
type cb_delete from commandbutton within w_main
end type
type cb_save from commandbutton within w_main
end type
type cb_close from commandbutton within w_main
end type
type dw_personlist from datawindow within w_main
end type
type sle_search from singlelineedit within w_main
end type
type st_status from statictext within w_main
end type
end forward

global type w_main from window
integer width = 3500
integer height = 2200
boolean titlebar = true
string title = "Person Management"
boolean controlmenu = true
boolean minbox = true
boolean maxbox = true
boolean resizable = true
long backcolor = 67108864
string icon = "app_icon.ico"
boolean center = true
cb_search cb_search
cb_add cb_add
cb_delete cb_delete
cb_save cb_save
cb_close cb_close
dw_personlist dw_personlist
sle_search sle_search
st_status st_status
end type
global w_main w_main

forward prototypes
public function integer wf_refresh_list ()
public function integer wf_validate_person (long al_person_id)
public function string wf_format_phone (string as_phone)
end prototypes

public function integer wf_refresh_list ();
  // Refresh the person list DataWindow
  integer li_rc

  dw_personlist.SetTransObject(sqlca)
  li_rc = dw_personlist.Retrieve()

  IF li_rc < 0 THEN
    st_status.text = "Error retrieving person list"
    RETURN -1
  END IF

  st_status.text = "Retrieved " + String(li_rc) + " records"
  RETURN li_rc
end function

public function integer wf_validate_person (long al_person_id);
  // Validate person record before save
  string ls_firstname, ls_lastname, ls_email
  integer li_row

  li_row = dw_personlist.GetRow()

  ls_firstname = dw_personlist.GetItemString(li_row, "first_name")
  ls_lastname  = dw_personlist.GetItemString(li_row, "last_name")
  ls_email     = dw_personlist.GetItemString(li_row, "email")

  // Validate required fields
  IF Trim(ls_firstname) = "" THEN
    MessageBox("Validation Error", "First name is required.")
    RETURN -1
  END IF

  IF Trim(ls_lastname) = "" THEN
    MessageBox("Validation Error", "Last name is required.")
    RETURN -1
  END IF

  // Validate email format
  IF Pos(ls_email, "@") = 0 OR Pos(ls_email, ".") = 0 THEN
    MessageBox("Validation Error", "Please enter a valid email address.")
    RETURN -1
  END IF

  RETURN 1
end function

public function string wf_format_phone (string as_phone);
  // Format phone number as (XXX) XXX-XXXX
  string ls_clean, ls_formatted
  integer li_i, li_len
  string ls_char

  ls_clean = ""
  li_len = Len(as_phone)

  // Strip non-numeric characters
  FOR li_i = 1 TO li_len
    ls_char = Mid(as_phone, li_i, 1)
    IF ls_char >= "0" AND ls_char <= "9" THEN
      ls_clean += ls_char
    END IF
  NEXT

  // Format if we have 10 digits
  IF Len(ls_clean) = 10 THEN
    ls_formatted = "(" + Mid(ls_clean, 1, 3) + ") " + Mid(ls_clean, 4, 3) + "-" + Mid(ls_clean, 7, 4)
  ELSE
    ls_formatted = as_phone
  END IF

  RETURN ls_formatted
end function

on w_main.create
  this.cb_search = create cb_search
  this.cb_add = create cb_add
  this.cb_delete = create cb_delete
  this.cb_save = create cb_save
  this.cb_close = create cb_close
  this.dw_personlist = create dw_personlist
  this.sle_search = create sle_search
  this.st_status = create st_status
  this.Control[] = { this.cb_search, this.cb_add, this.cb_delete, &
    this.cb_save, this.cb_close, this.dw_personlist, this.sle_search, &
    this.st_status }
end on

on w_main.destroy
  destroy(this.cb_search)
  destroy(this.cb_add)
  destroy(this.cb_delete)
  destroy(this.cb_save)
  destroy(this.cb_close)
  destroy(this.dw_personlist)
  destroy(this.sle_search)
  destroy(this.st_status)
end on

event open;
  wf_refresh_list()
end event

type cb_search from commandbutton within w_main
integer x = 1800
integer y = 32
integer width = 400
integer height = 100
string text = "Search"
end type

event clicked;
  string ls_search
  ls_search = sle_search.text

  IF Trim(ls_search) = "" THEN
    wf_refresh_list()
    RETURN
  END IF

  dw_personlist.SetTransObject(sqlca)
  dw_personlist.Retrieve(ls_search)
  st_status.text = "Search results for: " + ls_search
end event

type cb_add from commandbutton within w_main
integer x = 50
integer y = 1800
integer width = 400
integer height = 100
string text = "Add Person"
end type

event clicked;
  long ll_newrow
  ll_newrow = dw_personlist.InsertRow(0)
  dw_personlist.SetRow(ll_newrow)
  dw_personlist.ScrollToRow(ll_newrow)
  st_status.text = "New record added. Fill in details and click Save."
end event

type cb_delete from commandbutton within w_main
integer x = 500
integer y = 1800
integer width = 400
integer height = 100
string text = "Delete"
end type

event clicked;
  long ll_row
  integer li_confirm

  ll_row = dw_personlist.GetRow()

  IF ll_row <= 0 THEN
    MessageBox("Delete", "Please select a person to delete.")
    RETURN
  END IF

  li_confirm = MessageBox("Confirm Delete", &
    "Are you sure you want to delete this person?", &
    Question!, YesNo!)

  IF li_confirm = 1 THEN
    dw_personlist.DeleteRow(ll_row)
    dw_personlist.Update()
    COMMIT USING sqlca;
    wf_refresh_list()
    st_status.text = "Record deleted successfully."
  END IF
end event

type cb_save from commandbutton within w_main
integer x = 950
integer y = 1800
integer width = 400
integer height = 100
string text = "Save"
end type

event clicked;
  integer li_rc
  long ll_row

  ll_row = dw_personlist.GetRow()
  IF ll_row <= 0 THEN
    MessageBox("Save", "No record to save.")
    RETURN
  END IF

  // Validate before saving
  IF wf_validate_person(ll_row) < 0 THEN RETURN

  li_rc = dw_personlist.Update()

  IF li_rc = 1 THEN
    COMMIT USING sqlca;
    st_status.text = "Record saved successfully."
  ELSE
    ROLLBACK USING sqlca;
    st_status.text = "Error saving record: " + sqlca.SQLErrText
  END IF
end event

type cb_close from commandbutton within w_main
integer x = 1400
integer y = 1800
integer width = 400
integer height = 100
string text = "Close"
end type

event clicked;
  Close(Parent)
end event

type dw_personlist from datawindow within w_main
integer x = 50
integer y = 150
integer width = 3400
integer height = 1600
string dataobject = "d_person_list"
boolean hscrollbar = true
boolean vscrollbar = true
boolean livescroll = true
borderstyle borderstyle = stylelowered!
end type

type sle_search from singlelineedit within w_main
integer x = 50
integer y = 32
integer width = 1700
integer height = 100
borderstyle borderstyle = stylelowered!
end type

type st_status from statictext within w_main
integer x = 50
integer y = 1950
integer width = 3400
integer height = 80
string text = "Ready"
boolean focusrectangle = false
long backcolor = 67108864
end type
