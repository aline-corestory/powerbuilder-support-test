$PBExportHeader$w_person_detail.srw
forward
global type w_person_detail from window
end type
type dw_detail from datawindow within w_person_detail
end type
type cb_ok from commandbutton within w_person_detail
end type
type cb_cancel from commandbutton within w_person_detail
end type
type gb_address from groupbox within w_person_detail
end type
type sle_street from singlelineedit within w_person_detail
end type
type sle_city from singlelineedit within w_person_detail
end type
type ddlb_state from dropdownlistbox within w_person_detail
end type
type sle_zip from singlelineedit within w_person_detail
end type
end forward

global type w_person_detail from window
integer width = 2800
integer height = 2000
boolean titlebar = true
string title = "Person Details"
boolean controlmenu = true
boolean resizable = false
long backcolor = 67108864
boolean center = true
dw_detail dw_detail
cb_ok cb_ok
cb_cancel cb_cancel
gb_address gb_address
sle_street sle_street
sle_city sle_city
ddlb_state ddlb_state
sle_zip sle_zip
end type
global w_person_detail w_person_detail

type variables
  long il_person_id
  boolean ib_modified = false
end variables

forward prototypes
public function integer wf_load_person (long al_person_id)
public function integer wf_save_person ()
public function boolean wf_validate_address ()
public function decimal wf_calculate_age (date ad_birthdate)
end prototypes

public function integer wf_load_person (long al_person_id);
  integer li_rc

  il_person_id = al_person_id

  dw_detail.SetTransObject(sqlca)
  li_rc = dw_detail.Retrieve(al_person_id)

  IF li_rc < 0 THEN
    MessageBox("Error", "Could not load person details.")
    RETURN -1
  END IF

  // Populate address fields from the DataWindow
  IF li_rc > 0 THEN
    sle_street.text = dw_detail.GetItemString(1, "street_address")
    sle_city.text = dw_detail.GetItemString(1, "city")
    ddlb_state.text = dw_detail.GetItemString(1, "state_code")
    sle_zip.text = dw_detail.GetItemString(1, "zip_code")
  END IF

  ib_modified = false
  RETURN li_rc
end function

public function integer wf_save_person ();
  integer li_rc

  IF NOT wf_validate_address() THEN
    RETURN -1
  END IF

  // Push address fields back to DataWindow
  dw_detail.SetItem(1, "street_address", sle_street.text)
  dw_detail.SetItem(1, "city", sle_city.text)
  dw_detail.SetItem(1, "state_code", ddlb_state.text)
  dw_detail.SetItem(1, "zip_code", sle_zip.text)

  li_rc = dw_detail.Update()

  IF li_rc = 1 THEN
    COMMIT USING sqlca;
    ib_modified = false
  ELSE
    ROLLBACK USING sqlca;
    MessageBox("Save Error", "Could not save: " + sqlca.SQLErrText)
  END IF

  RETURN li_rc
end function

public function boolean wf_validate_address ();
  string ls_zip

  ls_zip = Trim(sle_zip.text)

  IF Len(ls_zip) > 0 AND Len(ls_zip) <> 5 AND Len(ls_zip) <> 10 THEN
    MessageBox("Validation", "ZIP code must be 5 or 10 characters (ZIP+4).")
    sle_zip.SetFocus()
    RETURN false
  END IF

  IF Len(Trim(sle_city.text)) > 0 AND Trim(ddlb_state.text) = "" THEN
    MessageBox("Validation", "Please select a state.")
    ddlb_state.SetFocus()
    RETURN false
  END IF

  RETURN true
end function

public function decimal wf_calculate_age (date ad_birthdate);
  // Calculate age in years from birthdate
  integer li_years
  date ld_today

  ld_today = Today()
  li_years = Year(ld_today) - Year(ad_birthdate)

  // Adjust if birthday hasn't occurred yet this year
  IF Month(ld_today) < Month(ad_birthdate) OR &
     (Month(ld_today) = Month(ad_birthdate) AND Day(ld_today) < Day(ad_birthdate)) THEN
    li_years = li_years - 1
  END IF

  RETURN li_years
end function

on w_person_detail.create
  this.dw_detail = create dw_detail
  this.cb_ok = create cb_ok
  this.cb_cancel = create cb_cancel
  this.gb_address = create gb_address
  this.sle_street = create sle_street
  this.sle_city = create sle_city
  this.ddlb_state = create ddlb_state
  this.sle_zip = create sle_zip
  this.Control[] = { this.dw_detail, this.cb_ok, this.cb_cancel, &
    this.gb_address, this.sle_street, this.sle_city, &
    this.ddlb_state, this.sle_zip }
end on

on w_person_detail.destroy
  destroy(this.dw_detail)
  destroy(this.cb_ok)
  destroy(this.cb_cancel)
  destroy(this.gb_address)
  destroy(this.sle_street)
  destroy(this.sle_city)
  destroy(this.ddlb_state)
  destroy(this.sle_zip)
end on

event closequery;
  integer li_rc
  IF ib_modified THEN
    li_rc = MessageBox("Unsaved Changes", &
      "You have unsaved changes. Save before closing?", &
      Question!, YesNoCancel!)
    CHOOSE CASE li_rc
      CASE 1  // Yes
        wf_save_person()
      CASE 2  // No
        // Discard changes
      CASE 3  // Cancel
        RETURN 1  // Prevent close
    END CHOOSE
  END IF
end event

type dw_detail from datawindow within w_person_detail
integer x = 50
integer y = 50
integer width = 2700
integer height = 900
string dataobject = "d_person_detail"
boolean vscrollbar = true
borderstyle borderstyle = stylelowered!
end type

event itemchanged;
  ib_modified = true
end event

type cb_ok from commandbutton within w_person_detail
integer x = 1600
integer y = 1700
integer width = 500
integer height = 100
string text = "OK"
boolean default = true
end type

event clicked;
  IF wf_save_person() = 1 THEN
    CloseWithReturn(Parent, 1)
  END IF
end event

type cb_cancel from commandbutton within w_person_detail
integer x = 2150
integer y = 1700
integer width = 500
integer height = 100
string text = "Cancel"
boolean cancel = true
end type

event clicked;
  CloseWithReturn(Parent, 0)
end event

type gb_address from groupbox within w_person_detail
integer x = 50
integer y = 1000
integer width = 2700
integer height = 600
string text = "Address Information"
end type

type sle_street from singlelineedit within w_person_detail
integer x = 200
integer y = 1100
integer width = 2400
integer height = 100
borderstyle borderstyle = stylelowered!
end type

type sle_city from singlelineedit within w_person_detail
integer x = 200
integer y = 1250
integer width = 1200
integer height = 100
borderstyle borderstyle = stylelowered!
end type

type ddlb_state from dropdownlistbox within w_person_detail
integer x = 1450
integer y = 1250
integer width = 500
integer height = 800
borderstyle borderstyle = stylelowered!
boolean sorted = true
string item[] = { "AL", "AK", "AZ", "AR", "CA", "CO", "CT", "DE", "FL", "GA", &
  "HI", "ID", "IL", "IN", "IA", "KS", "KY", "LA", "ME", "MD", &
  "MA", "MI", "MN", "MS", "MO", "MT", "NE", "NV", "NH", "NJ", &
  "NM", "NY", "NC", "ND", "OH", "OK", "OR", "PA", "RI", "SC", &
  "SD", "TN", "TX", "UT", "VT", "VA", "WA", "WV", "WI", "WY" }
end type

type sle_zip from singlelineedit within w_person_detail
integer x = 2000
integer y = 1250
integer width = 600
integer height = 100
borderstyle borderstyle = stylelowered!
string mask = "#####-####"
end type
