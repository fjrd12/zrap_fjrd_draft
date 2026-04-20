CLASS lhc_BookingSuppl DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS calculateTotalPrice FOR DETERMINE ON MODIFY
      IMPORTING keys FOR BookingSuppl~calculateTotalPrice.

    METHODS setBookSupplNumber FOR DETERMINE ON SAVE
      IMPORTING keys FOR BookingSuppl~setBookSupplNumber.

ENDCLASS.

CLASS lhc_BookingSuppl IMPLEMENTATION.

  METHOD calculateTotalPrice.

    " Read all parent UUIDs
    READ ENTITIES OF zR_Travel_D_FJ IN LOCAL MODE
        ENTITY BookingSuppl BY \_Travel
        FIELDS ( TravelUUID )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_travels).

    " Trigger Re-Calculation on Root Node
    MODIFY ENTITIES OF ZR_Travel_D_FJ IN LOCAL MODE
        ENTITY Travel
        EXECUTE reCalcTotalPrice
        FROM CORRESPONDING #( lt_travels ).

  ENDMETHOD.

  METHOD setBookSupplNumber.

    DATA lv_max_bookingsupplementid TYPE /dmo/booking_supplement_id.
    DATA lt_bookingsupplements_update TYPE TABLE FOR UPDATE zr_travel_d_fj\\BookingSuppl.

    " Read all bookings for the requested booking supplements
    " If multiple booking supplements of the same booking are requested, the booking is returned only once
    READ ENTITIES OF ZR_Travel_D_FJ IN LOCAL MODE
      ENTITY BookingSuppl BY \_Booking
      FIELDS ( BookingUUID )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_bookings).

    " Process all affected bookings. Read respective booking supplements for one booking
    LOOP AT lt_bookings INTO DATA(ls_booking).
      READ ENTITIES OF ZR_Travel_D_FJ IN LOCAL MODE
        ENTITY Booking BY \_BookingSupplement
        FIELDS ( BookingSupplementID )
        WITH VALUE #( ( %tky = ls_booking-%tky ) )
    RESULT DATA(bookingsupplements).

      " find max used bookingID in all bookings of this travel
      lv_max_bookingsupplementid = '00'.
      LOOP AT bookingsupplements INTO DATA(bookingsupplement).
        IF bookingsupplement-BookingSupplementID > lv_max_bookingsupplementid.
          lv_max_bookingsupplementid = bookingsupplement-BookingSupplementID.
        ENDIF.
      ENDLOOP.

      " Provide a booking supplement ID for all booking supplement of this booking that have none.
      LOOP AT bookingsupplements INTO bookingsupplement
           WHERE BookingSupplementID IS INITIAL.
        lv_max_bookingsupplementid += 1.
        APPEND VALUE #( %tky = bookingsupplement-%tky
                        BookingSupplementID = lv_max_bookingsupplementid )
          TO lt_bookingsupplements_update.
      ENDLOOP.
    ENDLOOP.

    MODIFY ENTITIES OF ZR_Travel_D_FJ IN LOCAL MODE
    ENTITY BookingSuppl
    UPDATE FIELDS ( BookingSupplementID ) WITH lt_bookingsupplements_update.


  ENDMETHOD.

ENDCLASS.
