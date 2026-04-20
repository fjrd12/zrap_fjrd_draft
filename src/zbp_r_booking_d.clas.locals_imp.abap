CLASS lhc_Booking DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS calculateTotalPrice FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Booking~calculateTotalPrice.
    METHODS setBookingDate FOR DETERMINE ON SAVE
      IMPORTING keys FOR Booking~setBookingDate.

    METHODS setBookingNumber FOR DETERMINE ON SAVE
      IMPORTING keys FOR Booking~setBookingNumber.
    METHODS validateCustomer FOR VALIDATE ON SAVE
      IMPORTING keys FOR Booking~validateCustomer.

ENDCLASS.

CLASS lhc_Booking IMPLEMENTATION.

  METHOD calculateTotalPrice.

    " Read all parent UUIDs
    READ ENTITIES OF ZR_Travel_D_FJ IN LOCAL MODE
      ENTITY booking BY \_Travel
      FIELDS ( TravelUUID )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_travels).

    " Trigger Re-Calculation on Root Node
    MODIFY ENTITIES OF ZR_Travel_D_FJ IN LOCAL MODE
      ENTITY Travel
      EXECUTE reCalcTotalPrice
      FROM CORRESPONDING #( lt_travels ).

  ENDMETHOD.

  METHOD setBookingDate.

    READ ENTITIES OF ZR_Travel_D_FJ IN LOCAL MODE
    ENTITY Booking
    FIELDS ( BookingDate )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_bookings).

    DELETE lt_bookings WHERE BookingDate IS NOT INITIAL.
    IF lt_bookings IS INITIAL.
      RETURN.
    ENDIF.

    LOOP AT lt_bookings ASSIGNING FIELD-SYMBOL(<booking>).
      <booking>-BookingDate = cl_abap_context_info=>get_system_date( ).
    ENDLOOP.

    MODIFY ENTITIES OF  ZR_Travel_D_FJ IN LOCAL MODE
      ENTITY Booking
      UPDATE FIELDS ( BookingDate )
      WITH CORRESPONDING #( lt_bookings ).
  ENDMETHOD.

  METHOD setBookingNumber.

    DATA: lt_bookings_update TYPE TABLE FOR UPDATE ZR_travel_d_fj\\Booking,
          lv_max_booking_id  TYPE /dmo/booking_id.

    READ ENTITIES OF ZR_travel_d_fj IN LOCAL MODE
    ENTITY Booking BY \_Travel
    FIELDS ( TravelUUID )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travels).

    LOOP AT lt_travels INTO DATA(ls_travel).

      READ ENTITIES OF ZR_travel_d_fj IN LOCAL MODE
      ENTITY Travel BY \_Booking
      FIELDS ( BookingID )
      WITH VALUE #( (  %tky = ls_travel-%tky ) )
      RESULT DATA(lt_bookings).

      lv_max_booking_id  = '000'.
      LOOP AT lt_bookings INTO DATA(booking).
        IF booking-BookingID > lv_max_booking_id.
          lv_max_booking_id = booking-BookingID.
        ENDIF.
      ENDLOOP.

      LOOP AT lt_bookings INTO DATA(ls_booking) WHERE BookingID IS INITIAL.
        lv_max_booking_id += 1.
        APPEND VALUE #( %tky = ls_booking-%tky
                         BookingID = lv_max_booking_id ) TO lt_bookings_update.
      ENDLOOP.

      MODIFY ENTITIES OF ZR_travel_d_fj IN LOCAL MODE
        ENTITY Booking
        UPDATE FIELDS ( BookingID )
        WITH lt_bookings_update.



    ENDLOOP.


  ENDMETHOD.

  METHOD validateCustomer.
  ENDMETHOD.

ENDCLASS.
