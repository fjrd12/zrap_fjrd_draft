CLASS lhc_Travel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Travel RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Travel RESULT result.
    METHODS precheck_create FOR PRECHECK
      IMPORTING entities FOR CREATE Travel.

    METHODS precheck_update FOR PRECHECK
      IMPORTING entities FOR UPDATE Travel.
    METHODS acceptTravel FOR MODIFY
      IMPORTING keys FOR ACTION Travel~acceptTravel RESULT result.

    METHODS deductDiscount FOR MODIFY
      IMPORTING keys FOR ACTION Travel~deductDiscount RESULT result.

    METHODS reCalcTotalPrice FOR MODIFY
      IMPORTING keys FOR ACTION Travel~reCalcTotalPrice.

    METHODS rejectTravel FOR MODIFY
      IMPORTING keys FOR ACTION Travel~rejectTravel RESULT result.
    METHODS calcToPrice FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Travel~calcToPrice.

    METHODS setStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Travel~setStatus.

    METHODS setTravelId FOR DETERMINE ON SAVE
      IMPORTING keys FOR Travel~setTravelId.
    METHODS validateCustomer FOR VALIDATE ON SAVE
      IMPORTING keys FOR Travel~validateCustomer.

ENDCLASS.

CLASS lhc_Travel IMPLEMENTATION.

  METHOD get_instance_authorizations.
*    READ ENTITIES OF zr_travel_d_fj IN LOCAL MODE
*      ENTITY Travel
*      FIELDS ( AgencyID )
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(lt_travels)
*      FAILED failed.
*
*    CHECK lt_travels IS NOT INITIAL.
*
*    IF lt_travels IS NOT INITIAL.
*
*      SELECT
*        FROM /dmo/a_travel_d AS a
*            INNER JOIN /dmo/agency AS b
*            ON a~agency_id = b~agency_id
*            FIELDS a~travel_uuid, a~agency_id, b~country_code
*            FOR ALL ENTRIES IN @lt_travels
*            WHERE a~travel_uuid = @lt_travels-TravelUUID
*            INTO TABLE @DATA(lt_country).
*
*      LOOP AT lt_travels INTO DATA(ls_travel).
*
*        READ TABLE lt_country INTO DATA(ls_country)
*                              WITH KEY travel_uuid = ls_travel-TravelUUID.
*
*        IF requested_authorizations-%update = if_abap_behv=>mk-on.
*
*          AUTHORITY-CHECK OBJECT '/DMO/TRVL'
*            ID '/DMO/CNTRY' FIELD ls_country-country_code
*            ID 'ACTVT' FIELD '02'.
*
*          APPEND VALUE #(  TravelUUID = ls_travel-TravelUUID
*                                  %update = COND #( WHEN sy-subrc = 0
*                                            THEN if_abap_behv=>auth-allowed
*                                            ELSE if_abap_behv=>auth-unauthorized ) ) TO result.
*          APPEND VALUE #( %tky =  ls_travel-%tky
*                          %msg = NEW /dmo/cm_flight_messages( textid = /dmo/cm_flight_messages=>not_authorized_for_agencyid
*                                                              agency_id = ls_travel-AgencyID
*                                                              severity = if_abap_behv_message=>severity-error )
*                          %element-AgencyID = if_abap_behv=>mk-on
*                          ) TO reported-travel.
*        ENDIF.
*
*        IF requested_authorizations-%delete = if_abap_behv=>mk-on.
*
*          AUTHORITY-CHECK OBJECT '/DMO/TRVL'
*            ID '/DMO/CNTRY' FIELD ls_country-country_code
*            ID 'ACTVT' FIELD '06'.
*
*          APPEND  VALUE #( TravelUUID = ls_travel-TravelUUID
*                                  %delete = COND #( WHEN sy-subrc = 0
*                                            THEN if_abap_behv=>auth-allowed
*                                            ELSE if_abap_behv=>auth-unauthorized ) ) TO result.
*
*          APPEND VALUE #( %tky =  ls_travel-%tky
*                                    %msg = NEW /dmo/cm_flight_messages( textid = /dmo/cm_flight_messages=>not_authorized_for_agencyid
*                                                                        agency_id = ls_travel-AgencyID
*                                                                        severity = if_abap_behv_message=>severity-error )
*                                    %element-AgencyID = if_abap_behv=>mk-on
*                                    ) TO reported-travel.
*
*        ENDIF.
*
*      ENDLOOP.
*    ENDIF.

*    IF requested_authorizations-%update = if_abap_behv=>mk-on.
*
*      AUTHORITY-CHECK OBJECT '/DMO/TRVL'
*        ID '/DMO/CNTRY' DUMMY
*        ID 'ACTVT' FIELD '02'.
*      result-%update = COND #( WHEN sy-subrc = 0  THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*    ENDIF.
*
*    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
*
*      AUTHORITY-CHECK OBJECT '/DMO/TRVL'
*        ID '/DMO/CNTRY' DUMMY
*        ID 'ACTVT' FIELD '03'.
*
*      result-%delete = COND #( WHEN sy-subrc = 0  THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*
*    ENDIF.
  ENDMETHOD.

  METHOD get_global_authorizations.

*    IF requested_authorizations-%create = if_abap_behv=>mk-on.
*
*      AUTHORITY-CHECK OBJECT '/DMO/TRVL'
*        ID '/DMO/CNTRY' DUMMY
*        ID 'ACTVT' FIELD '01'.
*
*      result-%create = COND #( WHEN sy-subrc = 0  THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*
*    ENDIF.
*
*    IF requested_authorizations-%update = if_abap_behv=>mk-on.
*
*      AUTHORITY-CHECK OBJECT '/DMO/TRVL'
*        ID '/DMO/CNTRY' DUMMY
*        ID 'ACTVT' FIELD '02'.
*      result-%update = COND #( WHEN sy-subrc = 0  THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*    ENDIF.
*
*    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
*
*      AUTHORITY-CHECK OBJECT '/DMO/TRVL'
*        ID '/DMO/CNTRY' DUMMY
*        ID 'ACTVT' FIELD '03'.
*
*      result-%delete = COND #( WHEN sy-subrc = 0  THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*
*    ENDIF.

  ENDMETHOD.

  METHOD precheck_create.
  ENDMETHOD.

  METHOD precheck_update.
    DATA lt_agency TYPE SORTED TABLE OF /dmo/agency WITH UNIQUE KEY agency_id.

    lt_agency = CORRESPONDING #( entities MAPPING agency_id = AgencyID EXCEPT * ).
    CHECK lt_agency IS NOT INITIAL.

    SELECT
    FROM /dmo/agency
    FIELDS agency_id, country_code
    FOR ALL ENTRIES IN @lt_agency
    WHERE agency_id = @lt_agency-agency_id
    INTO TABLE @DATA(lt_ag_ct).

    IF sy-subrc = 0.

      LOOP AT entities INTO DATA(ls_entity).

        READ TABLE lt_ag_ct ASSIGNING FIELD-SYMBOL(<ls_agency_ctry>)
                            WITH KEY agency_id = ls_entity-AgencyID.

        AUTHORITY-CHECK OBJECT '/DMO/TRVL'
            ID '/DMO/CNTRY' FIELD <ls_agency_ctry>-country_code
            ID 'ACTVT' FIELD '02'.

        IF sy-subrc IS NOT INITIAL.
          APPEND VALUE #(  %tky = ls_entity-%tky ) TO failed-travel.

          APPEND VALUE #( %tky =  ls_entity-%tky
                          %msg = NEW /dmo/cm_flight_messages( textid = /dmo/cm_flight_messages=>not_authorized_for_agencyid
                                                                        agency_id = ls_entity-AgencyID
                                                                        severity = if_abap_behv_message=>severity-error )
                                    %element-AgencyID = if_abap_behv=>mk-on
                                    ) TO reported-travel.
        ENDIF.

      ENDLOOP.
    ENDIF.


  ENDMETHOD.

  METHOD acceptTravel.

    MODIFY ENTITIES OF zr_travel_d_fj IN LOCAL MODE
    ENTITY Travel
    UPDATE FIELDS ( OverallStatus )
    WITH VALUE #( FOR key IN keys ( %tky  = key-%tky
                                    OverallStatus = 'A'
                 ) ).

    READ ENTITIES OF Zr_travel_d_fj IN LOCAL MODE
      ENTITY Travel
      ALL FIELDS WITH
          CORRESPONDING #(  keys )
      RESULT DATA(lt_travels).

    result = VALUE #( FOR travel IN lt_travels ( %tky = travel-%tky
                                                 %param = travel ) ).

  ENDMETHOD.

  METHOD deductDiscount.

    DATA(lt_keys) = keys.

    LOOP AT lt_keys INTO DATA(ls_keys)
      WHERE %param-discount IS INITIAL OR
            %param-discount GT 100 OR
            %param-discount LE 0.

      APPEND  VALUE #( %tky = ls_keys-%tky ) TO failed-travel.
      APPEND  VALUE #(  %tky      = ls_keys-%tky
                        %msg      = NEW /dmo/cm_flight_messages(
                        textid    = /dmo/cm_flight_messages=>discount_invalid
                        severity  = if_abap_behv_message=>severity-error )
                        %element-bookingfee = if_abap_behv=>mk-on
                        %action-deductdiscount = if_abap_behv=>mk-on
                        ) TO reported-travel .

      DELETE lt_keys.
    ENDLOOP.

    CHECK lt_keys IS NOT INITIAL.

    READ ENTITIES OF zr_travel_d_fj IN LOCAL MODE
    ENTITY Travel
    FIELDS (  BookingFee )
    WITH CORRESPONDING #( lt_keys )
    RESULT DATA(lt_travel).

    LOOP AT lt_travel INTO DATA(ls_travel).
      DATA lv_disc TYPE decfloat16.
      DATA lt_travel_new TYPE TABLE FOR UPDATE zr_travel_D_FJ.
      DATA(lv_discount) = lt_keys[ KEY id %tky = ls_travel-%tky ]-%param-discount.
      lv_disc = lv_discount  / 100.
      DATA(lv_dic_book_fee) = ls_travel-BookingFee - ( ls_travel-BookingFee * lv_disc ).

      APPEND VALUE #( %tky = ls_travel-%tky
                               Bookingfee = lv_dic_book_fee )  TO lt_travel_new.
    ENDLOOP.

    MODIFY ENTITIES OF zr_travel_d_fj IN LOCAL MODE
    ENTITY Travel
    UPDATE FIELDS ( BookingFee )
    WITH lt_travel_new.


    READ ENTITIES OF zr_travel_d_fj IN LOCAL MODE
    ENTITY Travel
    ALL FIELDS WITH CORRESPONDING #( lt_keys )
    RESULT DATA(lt_travel_updated).

    result = VALUE #( FOR ls_mo_travel IN lt_travel_updated ( %tky = ls_mo_travel-%tky
                                                              %param = ls_mo_travel ) ).

  ENDMETHOD.

  METHOD reCalcTotalPrice.


    TYPES: BEGIN OF ty_amount_ccode,
             amount   TYPE /dmo/total_price,
             currency TYPE /dmo/currency_code,
           END OF ty_amount_ccode.

    DATA: lt_amount TYPE STANDARD TABLE OF ty_amount_ccode.

    READ  ENTITIES OF zr_travel_d_fj IN LOCAL MODE
        ENTITY Travel
        FIELDS ( BookingFee CurrencyCode )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_travel).

    DELETE lt_travel WHERE CurrencyCode IS INITIAL.

    LOOP AT lt_travel ASSIGNING FIELD-SYMBOL(<travel>).

      lt_amount = VALUE #( ( amount   = <travel>-BookingFee
                             currency = <travel>-CurrencyCode    ) ).

      READ  ENTITIES OF zr_travel_d_fj IN LOCAL MODE
       ENTITY Travel BY \_Booking
       FIELDS ( FlightPrice CurrencyCode )
       WITH VALUE #( ( %tky = <travel>-%tky ) )
       RESULT DATA(lt_prices_booking).

      LOOP AT lt_prices_booking ASSIGNING FIELD-SYMBOL(<price_book>).
        COLLECT VALUE ty_amount_ccode(  amount = <price_book>-FlightPrice
                                        currency = <price_book>-CurrencyCode ) INTO lt_amount.
      ENDLOOP.

      READ  ENTITIES OF zr_travel_d_fj IN LOCAL MODE
      ENTITY Booking BY \_BookingSupplement
      FIELDS ( BookSupplPrice CurrencyCode )
      WITH CORRESPONDING #( lt_prices_booking )
      RESULT DATA(lt_prices_booking_sup).

      LOOP AT lt_prices_booking_sup ASSIGNING FIELD-SYMBOL(<price_book_sup>).
        COLLECT VALUE ty_amount_ccode(  amount   = <price_book_sup>-BookSupplPrice
                                        currency = <price_book_sup>-CurrencyCode ) INTO lt_amount.
      ENDLOOP.

      CLEAR <travel>-TotalPrice.

      LOOP AT lt_amount ASSIGNING FIELD-SYMBOL(<ls_amount>).
        IF <ls_amount>-currency = <travel>-CurrencyCode.
          <travel>-TotalPrice += <ls_amount>-amount.
        ELSE.

          /dmo/cl_flight_amdp=>convert_currency(
                EXPORTING
                  iv_amount               = <ls_amount>-amount
                  iv_currency_code_source = <ls_amount>-currency
                  iv_currency_code_target = <travel>-CurrencyCode
                  iv_exchange_rate_date   = cl_abap_context_info=>get_system_date( )
                IMPORTING
                  ev_amount               = DATA(converted_value) ).
          <travel>-TotalPrice +=  converted_value.

        ENDIF.

      ENDLOOP.

    ENDLOOP.

    MODIFY ENTITIES OF zr_travel_d_fj IN LOCAL MODE
    ENTITY Travel
    UPDATE FIELDS ( TotalPrice )
    WITH CORRESPONDING #( lt_travel ).


  ENDMETHOD.

  METHOD rejectTravel.

    MODIFY ENTITIES OF zr_travel_d_fj IN LOCAL MODE
  ENTITY Travel
  UPDATE FIELDS ( OverallStatus )
  WITH VALUE #( FOR key IN keys ( %tky  = key-%tky
                                  OverallStatus = 'X'
               ) ).

    READ ENTITIES OF Zr_travel_d_fj IN LOCAL MODE
      ENTITY Travel
      ALL FIELDS WITH
          CORRESPONDING #(  keys )
      RESULT DATA(lt_travels).

    result = VALUE #( FOR travel IN lt_travels ( %tky = travel-%tky
                                                 %param = travel ) ).

  ENDMETHOD.

  METHOD calcToPrice.

    MODIFY ENTITIES OF zr_travel_d_fj IN LOCAL MODE
      ENTITY Travel
      EXECUTE reCalcTotalPrice
      FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD setStatus.


    READ ENTITIES OF zr_travel_d_fj IN LOCAL MODE
    ENTITY Travel
    FIELDS ( OverallStatus )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travel).

    DELETE lt_travel WHERE OverallStatus IS NOT INITIAL.

    CHECK lt_travel IS NOT INITIAL.


    MODIFY ENTITIES OF zr_travel_d_fj IN LOCAL MODE
     ENTITY Travel
     UPDATE FIELDS ( OverallStatus )
     WITH VALUE #( FOR ls_travel IN lt_travel (  %tky          = ls_travel-%tky
                                                 OverallStatus = 'O' ) ).


  ENDMETHOD.

  METHOD setTravelId.

    READ ENTITIES OF zr_travel_d_fj IN LOCAL MODE
    ENTITY Travel
    FIELDS ( TravelID )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travel).

    DELETE lt_travel WHERE TravelID IS NOT INITIAL.

    CHECK lt_travel IS NOT INITIAL.

    SELECT
        FROM /dmo/a_travel_d
        FIELDS MAX( travel_id )
        INTO @DATA(lv_max_travelid).

    MODIFY ENTITIES OF zr_travel_d_fj IN LOCAL MODE
     ENTITY Travel
     UPDATE FIELDS ( TravelID )
     WITH VALUE #( FOR ls_travel IN lt_travel INDEX INTO lv_index (  %tky     = ls_travel-%tky
                                                                     TravelID = lv_max_travelid  + 1 ) ).

  ENDMETHOD.

  METHOD validateCustomer.
    READ ENTITIES OF zr_travel_d_fj IN LOCAL MODE
         ENTITY Travel
         FIELDS ( CustomerID )
         WITH CORRESPONDING #( keys )
         RESULT DATA(lt_travels).

    DATA lt_customers TYPE SORTED TABLE OF /dmo/customer WITH UNIQUE KEY customer_id.

    lt_customers = CORRESPONDING #( lt_travels DISCARDING DUPLICATES MAPPING customer_id = CustomerID EXCEPT * ).

    DELETE lt_customers WHERE customer_id IS INITIAL.

    IF lt_customers IS NOT INITIAL.

      SELECT FROM /dmo/customer
        FIELDS customer_id
        FOR ALL ENTRIES IN @lt_customers
        WHERE customer_id = @lt_customers-customer_id
        INTO TABLE @DATA(lt_valid_customers).

    ENDIF.

    LOOP AT lt_travels INTO DATA(ls_travel).

      APPEND VALUE #( %tky        = ls_travel-%tky
                      %state_area = 'VALIDATE_CUSTOMER' )
             TO reported-travel.

      IF ls_travel-CustomerID IS INITIAL.

        APPEND VALUE #( %tky = ls_travel-%tky ) TO failed-travel.

        APPEND VALUE #( %tky        = ls_travel-%tky
                        %state_area = 'VALIDATE_CUSTOMER'
                        %msg        = NEW /dmo/cm_flight_messages( textid   = /dmo/cm_flight_messages=>enter_customer_id
                                                                   severity = if_abap_behv_message=>severity-error )
                        %element-CustomerID = if_abap_behv=>mk-on  )
               TO reported-travel.
      ELSEIF ls_travel-CustomerID is not initial and not LINE_EXISTS(  lt_valid_customers[ customer_id = ls_travel-CustomerID  ] ).

      append value #( %tky = ls_travel-%tky ) to failed-travel.
      append value #(  %tky = ls_travel-%tky
                       %state_area = 'VALIDATE_CUSTOMER'
                       %msg = NEW /dmo/cm_flight_messages(
                                               customer_id = ls_travel-CustomerID
                                               textid      = /dmo/cm_flight_messages=>enter_customer_id
                                               severity = if_abap_behv_message=>severity-error )
                       %element-CustomerID = if_abap_behv=>mk-on  )
                       TO REPORTED-travel.


      ENDIF.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
