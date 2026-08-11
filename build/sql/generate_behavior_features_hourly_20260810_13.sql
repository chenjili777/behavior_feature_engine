insert overwrite table dws.dws_loan_gio_cust_behavior_feature_auto_pdi partition (data_date='20260810')
with
source_events as (
  select
    cast(mid_reg as string) as entity_id,
    cast(time as timestamp) as event_time,
    cast(eventname as string) as event_name,
    cast(data_date as string) as data_date,
    cast(sessionid as string) as session_id,
    cast(page as string) as page_code,
    cast(eventvariable as string) as content_id,
    cast(eventvariable as string) as item_id,
    cast(eventvariable as string) as order_id,
    cast(cast(null as double) as double) as duration_sec,
    cast(cast(null as double) as double) as scroll_depth,
    cast(cast(null as double) as double) as idle_duration_sec,
    cast(cast(null as double) as double) as amount,
    cast(clientversion as string) as app_version,
    cast(data_source as string) as channel,
    concat(
      cast(mid_reg as string),
      '|',
      cast(time as string),
      '|',
      coalesce(cast(eventname as string), ''),
      '|',
      coalesce(cast(sessionid as string), '')
    ) as hit_id
  from dwd.dwd_custom_event_detail
  where cast(data_date as string) between '20260711' and '20260810'
    and cast(time as timestamp) < cast('2026-08-10 14:00:00' as timestamp)
    and mid_reg is not null
    and date_format(cast(time as timestamp), 'yyyyMMdd') = cast(data_date as string)
    and data_source in ('NWD', 'ZRX')
    and eventname not in ('common_Request', 'common_jysp_log', 'common_Push', 'nwd_yjdlsdk_init', 'landing_performance_time')
    and not (eventname regexp 'appMessage|info_login')
),

event_features as (
  select
    entity_id,
    sum(case when ((event_name = 'APP_Android_open' or event_name = 'APP_iOS_open' or event_name = 'app_open' or event_name like '%login%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_app_login_cnt_1d,
    count(distinct case when ((event_name = 'APP_Android_open' or event_name = 'APP_iOS_open' or event_name = 'app_open' or event_name like '%login%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_app_login_active_days_1d,
    min(case when ((event_name = 'APP_Android_open' or event_name = 'APP_iOS_open' or event_name = 'app_open' or event_name like '%login%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_app_login_recency_hours_1d,
    sum(case when ((event_name = 'APP_Android_open' or event_name = 'APP_iOS_open' or event_name = 'app_open' or event_name like '%login%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_app_login_cnt_7d,
    count(distinct case when ((event_name = 'APP_Android_open' or event_name = 'APP_iOS_open' or event_name = 'app_open' or event_name like '%login%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_app_login_active_days_7d,
    min(case when ((event_name = 'APP_Android_open' or event_name = 'APP_iOS_open' or event_name = 'app_open' or event_name like '%login%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_app_login_recency_hours_7d,
    sum(case when ((event_name = 'APP_Android_open' or event_name = 'APP_iOS_open' or event_name = 'app_open' or event_name like '%login%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_app_login_cnt_30d,
    count(distinct case when ((event_name = 'APP_Android_open' or event_name = 'APP_iOS_open' or event_name = 'app_open' or event_name like '%login%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_app_login_active_days_30d,
    min(case when ((event_name = 'APP_Android_open' or event_name = 'APP_iOS_open' or event_name = 'app_open' or event_name like '%login%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_app_login_recency_hours_30d,
    sum(case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_page_view_cnt_1d,
    count(distinct case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_page_view_active_days_1d,
    count(distinct case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(page_code as string) end) as bf_user_page_view_page_code_cnt_1d,
    min(case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_page_view_recency_hours_1d,
    sum(case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_page_view_cnt_7d,
    count(distinct case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_page_view_active_days_7d,
    count(distinct case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(page_code as string) end) as bf_user_page_view_page_code_cnt_7d,
    min(case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_page_view_recency_hours_7d,
    sum(case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_page_view_cnt_30d,
    count(distinct case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_page_view_active_days_30d,
    count(distinct case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(page_code as string) end) as bf_user_page_view_page_code_cnt_30d,
    min(case when ((event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_page_view_recency_hours_30d,
    sum(case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_content_click_cnt_1d,
    count(distinct case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_content_click_active_days_1d,
    count(distinct case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(content_id as string) end) as bf_user_content_click_content_id_cnt_1d,
    min(case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_content_click_recency_hours_1d,
    sum(case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_content_click_cnt_7d,
    count(distinct case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_content_click_active_days_7d,
    count(distinct case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(content_id as string) end) as bf_user_content_click_content_id_cnt_7d,
    min(case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_content_click_recency_hours_7d,
    sum(case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_content_click_cnt_30d,
    count(distinct case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_content_click_active_days_30d,
    count(distinct case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(content_id as string) end) as bf_user_content_click_content_id_cnt_30d,
    min(case when ((event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_content_click_recency_hours_30d,
    sum(case when ((event_name like '%resource%expo' or event_name like '%resource%exp' or event_name like '%banner%expo' or event_name like '%card%expo' or event_name like '%_expo') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_resource_exposure_cnt_1d,
    count(distinct case when ((event_name like '%resource%expo' or event_name like '%resource%exp' or event_name like '%banner%expo' or event_name like '%card%expo' or event_name like '%_expo') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_resource_exposure_active_days_1d,
    sum(case when ((event_name like '%resource%expo' or event_name like '%resource%exp' or event_name like '%banner%expo' or event_name like '%card%expo' or event_name like '%_expo') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_resource_exposure_cnt_7d,
    count(distinct case when ((event_name like '%resource%expo' or event_name like '%resource%exp' or event_name like '%banner%expo' or event_name like '%card%expo' or event_name like '%_expo') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_resource_exposure_active_days_7d,
    sum(case when ((event_name like '%resource%expo' or event_name like '%resource%exp' or event_name like '%banner%expo' or event_name like '%card%expo' or event_name like '%_expo') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_resource_exposure_cnt_30d,
    count(distinct case when ((event_name like '%resource%expo' or event_name like '%resource%exp' or event_name like '%banner%expo' or event_name like '%card%expo' or event_name like '%_expo') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_resource_exposure_active_days_30d,
    sum(case when ((event_name like '%resource%ck' or event_name like '%resource%click' or event_name like '%banner%ck' or event_name like '%card%click' or event_name like '%_clck') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_resource_click_cnt_1d,
    count(distinct case when ((event_name like '%resource%ck' or event_name like '%resource%click' or event_name like '%banner%ck' or event_name like '%card%click' or event_name like '%_clck') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_resource_click_active_days_1d,
    min(case when ((event_name like '%resource%ck' or event_name like '%resource%click' or event_name like '%banner%ck' or event_name like '%card%click' or event_name like '%_clck') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_resource_click_recency_hours_1d,
    sum(case when ((event_name like '%resource%ck' or event_name like '%resource%click' or event_name like '%banner%ck' or event_name like '%card%click' or event_name like '%_clck') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_resource_click_cnt_7d,
    count(distinct case when ((event_name like '%resource%ck' or event_name like '%resource%click' or event_name like '%banner%ck' or event_name like '%card%click' or event_name like '%_clck') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_resource_click_active_days_7d,
    min(case when ((event_name like '%resource%ck' or event_name like '%resource%click' or event_name like '%banner%ck' or event_name like '%card%click' or event_name like '%_clck') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_resource_click_recency_hours_7d,
    sum(case when ((event_name like '%resource%ck' or event_name like '%resource%click' or event_name like '%banner%ck' or event_name like '%card%click' or event_name like '%_clck') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_resource_click_cnt_30d,
    count(distinct case when ((event_name like '%resource%ck' or event_name like '%resource%click' or event_name like '%banner%ck' or event_name like '%card%click' or event_name like '%_clck') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_resource_click_active_days_30d,
    min(case when ((event_name like '%resource%ck' or event_name like '%resource%click' or event_name like '%banner%ck' or event_name like '%card%click' or event_name like '%_clck') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_resource_click_recency_hours_30d,
    sum(case when ((event_name = 'search' or event_name like '%search%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_search_cnt_1d,
    count(distinct case when ((event_name = 'search' or event_name like '%search%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_search_active_days_1d,
    min(case when ((event_name = 'search' or event_name like '%search%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_search_recency_hours_1d,
    sum(case when ((event_name = 'search' or event_name like '%search%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_search_cnt_7d,
    count(distinct case when ((event_name = 'search' or event_name like '%search%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_search_active_days_7d,
    min(case when ((event_name = 'search' or event_name like '%search%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_search_recency_hours_7d,
    sum(case when ((event_name = 'search' or event_name like '%search%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_search_cnt_30d,
    count(distinct case when ((event_name = 'search' or event_name like '%search%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_search_active_days_30d,
    min(case when ((event_name = 'search' or event_name like '%search%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_search_recency_hours_30d,
    sum(case when ((event_name like '%_submit' or event_name like '%_sub' or event_name like '%_conf_but' or event_name like '%confirm%click') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_form_submit_cnt_1d,
    count(distinct case when ((event_name like '%_submit' or event_name like '%_sub' or event_name like '%_conf_but' or event_name like '%confirm%click') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_form_submit_active_days_1d,
    min(case when ((event_name like '%_submit' or event_name like '%_sub' or event_name like '%_conf_but' or event_name like '%confirm%click') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_form_submit_recency_hours_1d,
    sum(case when ((event_name like '%_submit' or event_name like '%_sub' or event_name like '%_conf_but' or event_name like '%confirm%click') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_form_submit_cnt_7d,
    count(distinct case when ((event_name like '%_submit' or event_name like '%_sub' or event_name like '%_conf_but' or event_name like '%confirm%click') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_form_submit_active_days_7d,
    min(case when ((event_name like '%_submit' or event_name like '%_sub' or event_name like '%_conf_but' or event_name like '%confirm%click') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_form_submit_recency_hours_7d,
    sum(case when ((event_name like '%_submit' or event_name like '%_sub' or event_name like '%_conf_but' or event_name like '%confirm%click') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_form_submit_cnt_30d,
    count(distinct case when ((event_name like '%_submit' or event_name like '%_sub' or event_name like '%_conf_but' or event_name like '%confirm%click') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_form_submit_active_days_30d,
    min(case when ((event_name like '%_submit' or event_name like '%_sub' or event_name like '%_conf_but' or event_name like '%confirm%click') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_form_submit_recency_hours_30d,
    sum(case when ((event_name = 'apply_start_prs' or event_name = 'home_jxdk_apply' or event_name like '%apply%click' or event_name like '%apply%ck') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_loan_apply_cnt_1d,
    count(distinct case when ((event_name = 'apply_start_prs' or event_name = 'home_jxdk_apply' or event_name like '%apply%click' or event_name like '%apply%ck') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_loan_apply_active_days_1d,
    min(case when ((event_name = 'apply_start_prs' or event_name = 'home_jxdk_apply' or event_name like '%apply%click' or event_name like '%apply%ck') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_loan_apply_recency_hours_1d,
    sum(case when ((event_name = 'apply_start_prs' or event_name = 'home_jxdk_apply' or event_name like '%apply%click' or event_name like '%apply%ck') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_loan_apply_cnt_7d,
    count(distinct case when ((event_name = 'apply_start_prs' or event_name = 'home_jxdk_apply' or event_name like '%apply%click' or event_name like '%apply%ck') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_loan_apply_active_days_7d,
    min(case when ((event_name = 'apply_start_prs' or event_name = 'home_jxdk_apply' or event_name like '%apply%click' or event_name like '%apply%ck') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_loan_apply_recency_hours_7d,
    sum(case when ((event_name = 'apply_start_prs' or event_name = 'home_jxdk_apply' or event_name like '%apply%click' or event_name like '%apply%ck') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_loan_apply_cnt_30d,
    count(distinct case when ((event_name = 'apply_start_prs' or event_name = 'home_jxdk_apply' or event_name like '%apply%click' or event_name like '%apply%ck') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_loan_apply_active_days_30d,
    min(case when ((event_name = 'apply_start_prs' or event_name = 'home_jxdk_apply' or event_name like '%apply%click' or event_name like '%apply%ck') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_loan_apply_recency_hours_30d,
    sum(case when ((event_name like '%confirmLoan%' or event_name like '%confirmloan%' or event_name = 'jrloan_12' or event_name = 'creditReading') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_confirmloan_page_view_cnt_1d,
    count(distinct case when ((event_name like '%confirmLoan%' or event_name like '%confirmloan%' or event_name = 'jrloan_12' or event_name = 'creditReading') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_confirmloan_page_view_active_days_1d,
    min(case when ((event_name like '%confirmLoan%' or event_name like '%confirmloan%' or event_name = 'jrloan_12' or event_name = 'creditReading') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_confirmloan_page_view_recency_hours_1d,
    sum(case when ((event_name like '%confirmLoan%' or event_name like '%confirmloan%' or event_name = 'jrloan_12' or event_name = 'creditReading') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_confirmloan_page_view_cnt_7d,
    count(distinct case when ((event_name like '%confirmLoan%' or event_name like '%confirmloan%' or event_name = 'jrloan_12' or event_name = 'creditReading') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_confirmloan_page_view_active_days_7d,
    min(case when ((event_name like '%confirmLoan%' or event_name like '%confirmloan%' or event_name = 'jrloan_12' or event_name = 'creditReading') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_confirmloan_page_view_recency_hours_7d,
    sum(case when ((event_name like '%confirmLoan%' or event_name like '%confirmloan%' or event_name = 'jrloan_12' or event_name = 'creditReading') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_confirmloan_page_view_cnt_30d,
    count(distinct case when ((event_name like '%confirmLoan%' or event_name like '%confirmloan%' or event_name = 'jrloan_12' or event_name = 'creditReading') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_confirmloan_page_view_active_days_30d,
    min(case when ((event_name like '%confirmLoan%' or event_name like '%confirmloan%' or event_name = 'jrloan_12' or event_name = 'creditReading') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_confirmloan_page_view_recency_hours_30d,
    sum(case when ((event_name like '%cashier%' or event_name like '%payMode%' or event_name = 'colse_page' or event_name = 'colse_advance_page') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_payment_page_view_cnt_1d,
    count(distinct case when ((event_name like '%cashier%' or event_name like '%payMode%' or event_name = 'colse_page' or event_name = 'colse_advance_page') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_payment_page_view_active_days_1d,
    min(case when ((event_name like '%cashier%' or event_name like '%payMode%' or event_name = 'colse_page' or event_name = 'colse_advance_page') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_payment_page_view_recency_hours_1d,
    sum(case when ((event_name like '%cashier%' or event_name like '%payMode%' or event_name = 'colse_page' or event_name = 'colse_advance_page') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_payment_page_view_cnt_7d,
    count(distinct case when ((event_name like '%cashier%' or event_name like '%payMode%' or event_name = 'colse_page' or event_name = 'colse_advance_page') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_payment_page_view_active_days_7d,
    min(case when ((event_name like '%cashier%' or event_name like '%payMode%' or event_name = 'colse_page' or event_name = 'colse_advance_page') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_payment_page_view_recency_hours_7d,
    sum(case when ((event_name like '%cashier%' or event_name like '%payMode%' or event_name = 'colse_page' or event_name = 'colse_advance_page') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_payment_page_view_cnt_30d,
    count(distinct case when ((event_name like '%cashier%' or event_name like '%payMode%' or event_name = 'colse_page' or event_name = 'colse_advance_page') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_payment_page_view_active_days_30d,
    min(case when ((event_name like '%cashier%' or event_name like '%payMode%' or event_name = 'colse_page' or event_name = 'colse_advance_page') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_payment_page_view_recency_hours_30d,
    sum(case when ((event_name like '%loan%submit%' or event_name like '%pay_now' or event_name = 'jrrepayment_affirm' or event_name like '%confirmBottom_click') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_order_submit_cnt_1d,
    count(distinct case when ((event_name like '%loan%submit%' or event_name like '%pay_now' or event_name = 'jrrepayment_affirm' or event_name like '%confirmBottom_click') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_order_submit_active_days_1d,
    min(case when ((event_name like '%loan%submit%' or event_name like '%pay_now' or event_name = 'jrrepayment_affirm' or event_name like '%confirmBottom_click') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_order_submit_recency_hours_1d,
    sum(case when ((event_name like '%loan%submit%' or event_name like '%pay_now' or event_name = 'jrrepayment_affirm' or event_name like '%confirmBottom_click') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_order_submit_cnt_7d,
    count(distinct case when ((event_name like '%loan%submit%' or event_name like '%pay_now' or event_name = 'jrrepayment_affirm' or event_name like '%confirmBottom_click') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_order_submit_active_days_7d,
    min(case when ((event_name like '%loan%submit%' or event_name like '%pay_now' or event_name = 'jrrepayment_affirm' or event_name like '%confirmBottom_click') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_order_submit_recency_hours_7d,
    sum(case when ((event_name like '%loan%submit%' or event_name like '%pay_now' or event_name = 'jrrepayment_affirm' or event_name like '%confirmBottom_click') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_order_submit_cnt_30d,
    count(distinct case when ((event_name like '%loan%submit%' or event_name like '%pay_now' or event_name = 'jrrepayment_affirm' or event_name like '%confirmBottom_click') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_order_submit_active_days_30d,
    min(case when ((event_name like '%loan%submit%' or event_name like '%pay_now' or event_name = 'jrrepayment_affirm' or event_name like '%confirmBottom_click') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_order_submit_recency_hours_30d,
    sum(case when ((event_name like '%paysuccess%' or event_name like '%pay_success%' or event_name = 'wx_paysuccess_page' or event_name = 'paysuccess_page') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_payment_success_cnt_1d,
    count(distinct case when ((event_name like '%paysuccess%' or event_name like '%pay_success%' or event_name = 'wx_paysuccess_page' or event_name = 'paysuccess_page') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_payment_success_active_days_1d,
    min(case when ((event_name like '%paysuccess%' or event_name like '%pay_success%' or event_name = 'wx_paysuccess_page' or event_name = 'paysuccess_page') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_payment_success_recency_hours_1d,
    sum(case when ((event_name like '%paysuccess%' or event_name like '%pay_success%' or event_name = 'wx_paysuccess_page' or event_name = 'paysuccess_page') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_payment_success_cnt_7d,
    count(distinct case when ((event_name like '%paysuccess%' or event_name like '%pay_success%' or event_name = 'wx_paysuccess_page' or event_name = 'paysuccess_page') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_payment_success_active_days_7d,
    min(case when ((event_name like '%paysuccess%' or event_name like '%pay_success%' or event_name = 'wx_paysuccess_page' or event_name = 'paysuccess_page') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_payment_success_recency_hours_7d,
    sum(case when ((event_name like '%paysuccess%' or event_name like '%pay_success%' or event_name = 'wx_paysuccess_page' or event_name = 'paysuccess_page') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_payment_success_cnt_30d,
    count(distinct case when ((event_name like '%paysuccess%' or event_name like '%pay_success%' or event_name = 'wx_paysuccess_page' or event_name = 'paysuccess_page') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_payment_success_active_days_30d,
    min(case when ((event_name like '%paysuccess%' or event_name like '%pay_success%' or event_name = 'wx_paysuccess_page' or event_name = 'paysuccess_page') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_payment_success_recency_hours_30d,
    sum(case when ((event_name like '%coupon%expo' or event_name like '%coupon%exp' or event_name like '%coupon%page' or event_name like '%coupon%view') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_coupon_view_cnt_1d,
    count(distinct case when ((event_name like '%coupon%expo' or event_name like '%coupon%exp' or event_name like '%coupon%page' or event_name like '%coupon%view') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_coupon_view_active_days_1d,
    min(case when ((event_name like '%coupon%expo' or event_name like '%coupon%exp' or event_name like '%coupon%page' or event_name like '%coupon%view') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_coupon_view_recency_hours_1d,
    sum(case when ((event_name like '%coupon%expo' or event_name like '%coupon%exp' or event_name like '%coupon%page' or event_name like '%coupon%view') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_coupon_view_cnt_7d,
    count(distinct case when ((event_name like '%coupon%expo' or event_name like '%coupon%exp' or event_name like '%coupon%page' or event_name like '%coupon%view') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_coupon_view_active_days_7d,
    min(case when ((event_name like '%coupon%expo' or event_name like '%coupon%exp' or event_name like '%coupon%page' or event_name like '%coupon%view') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_coupon_view_recency_hours_7d,
    sum(case when ((event_name like '%coupon%expo' or event_name like '%coupon%exp' or event_name like '%coupon%page' or event_name like '%coupon%view') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_coupon_view_cnt_30d,
    count(distinct case when ((event_name like '%coupon%expo' or event_name like '%coupon%exp' or event_name like '%coupon%page' or event_name like '%coupon%view') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_coupon_view_active_days_30d,
    min(case when ((event_name like '%coupon%expo' or event_name like '%coupon%exp' or event_name like '%coupon%page' or event_name like '%coupon%view') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_coupon_view_recency_hours_30d,
    sum(case when ((event_name like '%coupon%ck' or event_name like '%coupon%click' or event_name = 'advance_coupon_btn') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_coupon_click_cnt_1d,
    count(distinct case when ((event_name like '%coupon%ck' or event_name like '%coupon%click' or event_name = 'advance_coupon_btn') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_coupon_click_active_days_1d,
    min(case when ((event_name like '%coupon%ck' or event_name like '%coupon%click' or event_name = 'advance_coupon_btn') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_coupon_click_recency_hours_1d,
    sum(case when ((event_name like '%coupon%ck' or event_name like '%coupon%click' or event_name = 'advance_coupon_btn') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_coupon_click_cnt_7d,
    count(distinct case when ((event_name like '%coupon%ck' or event_name like '%coupon%click' or event_name = 'advance_coupon_btn') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_coupon_click_active_days_7d,
    min(case when ((event_name like '%coupon%ck' or event_name like '%coupon%click' or event_name = 'advance_coupon_btn') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_coupon_click_recency_hours_7d,
    sum(case when ((event_name like '%coupon%ck' or event_name like '%coupon%click' or event_name = 'advance_coupon_btn') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_coupon_click_cnt_30d,
    count(distinct case when ((event_name like '%coupon%ck' or event_name like '%coupon%click' or event_name = 'advance_coupon_btn') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_coupon_click_active_days_30d,
    min(case when ((event_name like '%coupon%ck' or event_name like '%coupon%click' or event_name = 'advance_coupon_btn') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_coupon_click_recency_hours_30d,
    sum(case when ((event_name = 'common_screenshot' or event_name = 'screen_shot' or event_name = 'screenshot' or event_name like '%screenshot%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_screenshot_cnt_1d,
    count(distinct case when ((event_name = 'common_screenshot' or event_name = 'screen_shot' or event_name = 'screenshot' or event_name like '%screenshot%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_screenshot_active_days_1d,
    min(case when ((event_name = 'common_screenshot' or event_name = 'screen_shot' or event_name = 'screenshot' or event_name like '%screenshot%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_screenshot_recency_hours_1d,
    sum(case when ((event_name = 'common_screenshot' or event_name = 'screen_shot' or event_name = 'screenshot' or event_name like '%screenshot%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_screenshot_cnt_7d,
    count(distinct case when ((event_name = 'common_screenshot' or event_name = 'screen_shot' or event_name = 'screenshot' or event_name like '%screenshot%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_screenshot_active_days_7d,
    min(case when ((event_name = 'common_screenshot' or event_name = 'screen_shot' or event_name = 'screenshot' or event_name like '%screenshot%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_screenshot_recency_hours_7d,
    sum(case when ((event_name = 'common_screenshot' or event_name = 'screen_shot' or event_name = 'screenshot' or event_name like '%screenshot%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_screenshot_cnt_30d,
    count(distinct case when ((event_name = 'common_screenshot' or event_name = 'screen_shot' or event_name = 'screenshot' or event_name like '%screenshot%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_screenshot_active_days_30d,
    min(case when ((event_name = 'common_screenshot' or event_name = 'screen_shot' or event_name = 'screenshot' or event_name like '%screenshot%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_screenshot_recency_hours_30d,
    sum(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_exit' or event_name = 'app_close' or event_name = 'app_leave' or event_name = 'app_quit') or (event_name = 'app_killed' or event_name = 'app_clear_background' or event_name = 'clear_background') or (event_name = 'app_uninstall_suspected' or event_name = 'push_token_invalid' or event_name = 'uninstall_callback')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_exit_signal_cnt_1d,
    count(distinct case when (((event_name = 'common_appActivityStatus' or event_name = 'app_exit' or event_name = 'app_close' or event_name = 'app_leave' or event_name = 'app_quit') or (event_name = 'app_killed' or event_name = 'app_clear_background' or event_name = 'clear_background') or (event_name = 'app_uninstall_suspected' or event_name = 'push_token_invalid' or event_name = 'uninstall_callback')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_exit_signal_active_days_1d,
    min(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_exit' or event_name = 'app_close' or event_name = 'app_leave' or event_name = 'app_quit') or (event_name = 'app_killed' or event_name = 'app_clear_background' or event_name = 'clear_background') or (event_name = 'app_uninstall_suspected' or event_name = 'push_token_invalid' or event_name = 'uninstall_callback')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_exit_signal_recency_hours_1d,
    sum(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_exit' or event_name = 'app_close' or event_name = 'app_leave' or event_name = 'app_quit') or (event_name = 'app_killed' or event_name = 'app_clear_background' or event_name = 'clear_background') or (event_name = 'app_uninstall_suspected' or event_name = 'push_token_invalid' or event_name = 'uninstall_callback')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_exit_signal_cnt_7d,
    count(distinct case when (((event_name = 'common_appActivityStatus' or event_name = 'app_exit' or event_name = 'app_close' or event_name = 'app_leave' or event_name = 'app_quit') or (event_name = 'app_killed' or event_name = 'app_clear_background' or event_name = 'clear_background') or (event_name = 'app_uninstall_suspected' or event_name = 'push_token_invalid' or event_name = 'uninstall_callback')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_exit_signal_active_days_7d,
    min(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_exit' or event_name = 'app_close' or event_name = 'app_leave' or event_name = 'app_quit') or (event_name = 'app_killed' or event_name = 'app_clear_background' or event_name = 'clear_background') or (event_name = 'app_uninstall_suspected' or event_name = 'push_token_invalid' or event_name = 'uninstall_callback')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_exit_signal_recency_hours_7d,
    sum(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_exit' or event_name = 'app_close' or event_name = 'app_leave' or event_name = 'app_quit') or (event_name = 'app_killed' or event_name = 'app_clear_background' or event_name = 'clear_background') or (event_name = 'app_uninstall_suspected' or event_name = 'push_token_invalid' or event_name = 'uninstall_callback')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_exit_signal_cnt_30d,
    count(distinct case when (((event_name = 'common_appActivityStatus' or event_name = 'app_exit' or event_name = 'app_close' or event_name = 'app_leave' or event_name = 'app_quit') or (event_name = 'app_killed' or event_name = 'app_clear_background' or event_name = 'clear_background') or (event_name = 'app_uninstall_suspected' or event_name = 'push_token_invalid' or event_name = 'uninstall_callback')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_exit_signal_active_days_30d,
    min(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_exit' or event_name = 'app_close' or event_name = 'app_leave' or event_name = 'app_quit') or (event_name = 'app_killed' or event_name = 'app_clear_background' or event_name = 'clear_background') or (event_name = 'app_uninstall_suspected' or event_name = 'push_token_invalid' or event_name = 'uninstall_callback')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_exit_signal_recency_hours_30d,
    sum(case when (((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') or (event_name = 'quick_back' or event_name like '%quick%back%') or (event_name = 'frequent_click' or event_name = 'rage_click' or event_name like '%rage%click%') or (event_name like '%permission%reject%' or event_name like '%auth%reject%' or event_name like '%deny%') or (event_name like '%network%error%' or event_name like '%net%interrupt%' or event_name = 'common_Error') or (event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_friction_signal_cnt_1d,
    count(distinct case when (((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') or (event_name = 'quick_back' or event_name like '%quick%back%') or (event_name = 'frequent_click' or event_name = 'rage_click' or event_name like '%rage%click%') or (event_name like '%permission%reject%' or event_name like '%auth%reject%' or event_name like '%deny%') or (event_name like '%network%error%' or event_name like '%net%interrupt%' or event_name = 'common_Error') or (event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_friction_signal_active_days_1d,
    min(case when (((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') or (event_name = 'quick_back' or event_name like '%quick%back%') or (event_name = 'frequent_click' or event_name = 'rage_click' or event_name like '%rage%click%') or (event_name like '%permission%reject%' or event_name like '%auth%reject%' or event_name like '%deny%') or (event_name like '%network%error%' or event_name like '%net%interrupt%' or event_name = 'common_Error') or (event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_friction_signal_recency_hours_1d,
    sum(case when (((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') or (event_name = 'quick_back' or event_name like '%quick%back%') or (event_name = 'frequent_click' or event_name = 'rage_click' or event_name like '%rage%click%') or (event_name like '%permission%reject%' or event_name like '%auth%reject%' or event_name like '%deny%') or (event_name like '%network%error%' or event_name like '%net%interrupt%' or event_name = 'common_Error') or (event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_friction_signal_cnt_7d,
    count(distinct case when (((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') or (event_name = 'quick_back' or event_name like '%quick%back%') or (event_name = 'frequent_click' or event_name = 'rage_click' or event_name like '%rage%click%') or (event_name like '%permission%reject%' or event_name like '%auth%reject%' or event_name like '%deny%') or (event_name like '%network%error%' or event_name like '%net%interrupt%' or event_name = 'common_Error') or (event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_friction_signal_active_days_7d,
    min(case when (((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') or (event_name = 'quick_back' or event_name like '%quick%back%') or (event_name = 'frequent_click' or event_name = 'rage_click' or event_name like '%rage%click%') or (event_name like '%permission%reject%' or event_name like '%auth%reject%' or event_name like '%deny%') or (event_name like '%network%error%' or event_name like '%net%interrupt%' or event_name = 'common_Error') or (event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_friction_signal_recency_hours_7d,
    sum(case when (((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') or (event_name = 'quick_back' or event_name like '%quick%back%') or (event_name = 'frequent_click' or event_name = 'rage_click' or event_name like '%rage%click%') or (event_name like '%permission%reject%' or event_name like '%auth%reject%' or event_name like '%deny%') or (event_name like '%network%error%' or event_name like '%net%interrupt%' or event_name = 'common_Error') or (event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_friction_signal_cnt_30d,
    count(distinct case when (((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') or (event_name = 'quick_back' or event_name like '%quick%back%') or (event_name = 'frequent_click' or event_name = 'rage_click' or event_name like '%rage%click%') or (event_name like '%permission%reject%' or event_name like '%auth%reject%' or event_name like '%deny%') or (event_name like '%network%error%' or event_name like '%net%interrupt%' or event_name = 'common_Error') or (event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_friction_signal_active_days_30d,
    min(case when (((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') or (event_name = 'quick_back' or event_name like '%quick%back%') or (event_name = 'frequent_click' or event_name = 'rage_click' or event_name like '%rage%click%') or (event_name like '%permission%reject%' or event_name like '%auth%reject%' or event_name like '%deny%') or (event_name like '%network%error%' or event_name like '%net%interrupt%' or event_name = 'common_Error') or (event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_friction_signal_recency_hours_30d,
    sum(case when (((event_name = 'app_foreground' or event_name = 'app_to_foreground') or (event_name = 'page_scroll' or event_name like '%scroll%') or (event_name = 'deep_scroll' or event_name like '%deep%scroll%') or (event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_engagement_signal_cnt_1d,
    count(distinct case when (((event_name = 'app_foreground' or event_name = 'app_to_foreground') or (event_name = 'page_scroll' or event_name like '%scroll%') or (event_name = 'deep_scroll' or event_name like '%deep%scroll%') or (event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_engagement_signal_active_days_1d,
    min(case when (((event_name = 'app_foreground' or event_name = 'app_to_foreground') or (event_name = 'page_scroll' or event_name like '%scroll%') or (event_name = 'deep_scroll' or event_name like '%deep%scroll%') or (event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_engagement_signal_recency_hours_1d,
    sum(case when (((event_name = 'app_foreground' or event_name = 'app_to_foreground') or (event_name = 'page_scroll' or event_name like '%scroll%') or (event_name = 'deep_scroll' or event_name like '%deep%scroll%') or (event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_engagement_signal_cnt_7d,
    count(distinct case when (((event_name = 'app_foreground' or event_name = 'app_to_foreground') or (event_name = 'page_scroll' or event_name like '%scroll%') or (event_name = 'deep_scroll' or event_name like '%deep%scroll%') or (event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_engagement_signal_active_days_7d,
    min(case when (((event_name = 'app_foreground' or event_name = 'app_to_foreground') or (event_name = 'page_scroll' or event_name like '%scroll%') or (event_name = 'deep_scroll' or event_name like '%deep%scroll%') or (event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_engagement_signal_recency_hours_7d,
    sum(case when (((event_name = 'app_foreground' or event_name = 'app_to_foreground') or (event_name = 'page_scroll' or event_name like '%scroll%') or (event_name = 'deep_scroll' or event_name like '%deep%scroll%') or (event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_engagement_signal_cnt_30d,
    count(distinct case when (((event_name = 'app_foreground' or event_name = 'app_to_foreground') or (event_name = 'page_scroll' or event_name like '%scroll%') or (event_name = 'deep_scroll' or event_name like '%deep%scroll%') or (event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_engagement_signal_active_days_30d,
    min(case when (((event_name = 'app_foreground' or event_name = 'app_to_foreground') or (event_name = 'page_scroll' or event_name like '%scroll%') or (event_name = 'deep_scroll' or event_name like '%deep%scroll%') or (event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_engagement_signal_recency_hours_30d,
    sum(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') or (event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_hesitation_signal_cnt_1d,
    count(distinct case when (((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') or (event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_hesitation_signal_active_days_1d,
    min(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') or (event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%')) and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_hesitation_signal_recency_hours_1d,
    sum(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') or (event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_hesitation_signal_cnt_7d,
    count(distinct case when (((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') or (event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_hesitation_signal_active_days_7d,
    min(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') or (event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%')) and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_hesitation_signal_recency_hours_7d,
    sum(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') or (event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_hesitation_signal_cnt_30d,
    count(distinct case when (((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') or (event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_hesitation_signal_active_days_30d,
    min(case when (((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') or (event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%')) and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_hesitation_signal_recency_hours_30d,
    sum(case when ((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_page_back_cnt_1d,
    count(distinct case when ((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_page_back_active_days_1d,
    min(case when ((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_page_back_recency_hours_1d,
    sum(case when ((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_page_back_cnt_7d,
    count(distinct case when ((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_page_back_active_days_7d,
    min(case when ((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_page_back_recency_hours_7d,
    sum(case when ((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_page_back_cnt_30d,
    count(distinct case when ((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_page_back_active_days_30d,
    min(case when ((event_name like '%_back' or event_name like '%back%_ck' or event_name like '%back%_click' or event_name = 'advance_back_clck') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_page_back_recency_hours_30d,
    sum(case when ((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_app_background_cnt_1d,
    count(distinct case when ((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_app_background_active_days_1d,
    min(case when ((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_app_background_recency_hours_1d,
    sum(case when ((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_app_background_cnt_7d,
    count(distinct case when ((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_app_background_active_days_7d,
    min(case when ((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_app_background_recency_hours_7d,
    sum(case when ((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_app_background_cnt_30d,
    count(distinct case when ((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_app_background_active_days_30d,
    min(case when ((event_name = 'common_appActivityStatus' or event_name = 'app_background' or event_name = 'app_to_background') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_app_background_recency_hours_30d,
    sum(case when ((event_name = 'page_scroll' or event_name like '%scroll%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_page_scroll_cnt_1d,
    max(case when ((event_name = 'page_scroll' or event_name like '%scroll%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(scroll_depth as double) end) as bf_user_page_scroll_scroll_depth_max_1d,
    avg(case when ((event_name = 'page_scroll' or event_name like '%scroll%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(scroll_depth as double) end) as bf_user_page_scroll_scroll_depth_avg_1d,
    sum(case when ((event_name = 'page_scroll' or event_name like '%scroll%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_page_scroll_cnt_7d,
    max(case when ((event_name = 'page_scroll' or event_name like '%scroll%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(scroll_depth as double) end) as bf_user_page_scroll_scroll_depth_max_7d,
    avg(case when ((event_name = 'page_scroll' or event_name like '%scroll%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(scroll_depth as double) end) as bf_user_page_scroll_scroll_depth_avg_7d,
    sum(case when ((event_name = 'page_scroll' or event_name like '%scroll%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_page_scroll_cnt_30d,
    max(case when ((event_name = 'page_scroll' or event_name like '%scroll%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(scroll_depth as double) end) as bf_user_page_scroll_scroll_depth_max_30d,
    avg(case when ((event_name = 'page_scroll' or event_name like '%scroll%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(scroll_depth as double) end) as bf_user_page_scroll_scroll_depth_avg_30d,
    sum(case when ((event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_long_stay_cnt_1d,
    avg(case when ((event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(duration_sec as double) end) as bf_user_long_stay_duration_sec_avg_1d,
    max(case when ((event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(duration_sec as double) end) as bf_user_long_stay_duration_sec_max_1d,
    sum(case when ((event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_long_stay_cnt_7d,
    avg(case when ((event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(duration_sec as double) end) as bf_user_long_stay_duration_sec_avg_7d,
    max(case when ((event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(duration_sec as double) end) as bf_user_long_stay_duration_sec_max_7d,
    sum(case when ((event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_long_stay_cnt_30d,
    avg(case when ((event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(duration_sec as double) end) as bf_user_long_stay_duration_sec_avg_30d,
    max(case when ((event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(duration_sec as double) end) as bf_user_long_stay_duration_sec_max_30d,
    sum(case when ((event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_idle_timeout_cnt_1d,
    sum(case when ((event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then coalesce(cast(idle_duration_sec as double), 0.0) else 0.0 end) as bf_user_idle_timeout_idle_duration_sec_sum_1d,
    max(case when ((event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(idle_duration_sec as double) end) as bf_user_idle_timeout_idle_duration_sec_max_1d,
    sum(case when ((event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_idle_timeout_cnt_7d,
    sum(case when ((event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then coalesce(cast(idle_duration_sec as double), 0.0) else 0.0 end) as bf_user_idle_timeout_idle_duration_sec_sum_7d,
    max(case when ((event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(idle_duration_sec as double) end) as bf_user_idle_timeout_idle_duration_sec_max_7d,
    sum(case when ((event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_idle_timeout_cnt_30d,
    sum(case when ((event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then coalesce(cast(idle_duration_sec as double), 0.0) else 0.0 end) as bf_user_idle_timeout_idle_duration_sec_sum_30d,
    max(case when ((event_name = 'idle_timeout' or event_name = 'no_operation_timeout' or event_name like '%idle%') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then cast(idle_duration_sec as double) end) as bf_user_idle_timeout_idle_duration_sec_max_30d,
    sum(case when ((event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_payment_interrupt_cnt_1d,
    count(distinct case when ((event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_payment_interrupt_active_days_1d,
    min(case when ((event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page') and data_date between '20260809' and '20260810' and event_time >= cast('2026-08-09 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_payment_interrupt_recency_hours_1d,
    sum(case when ((event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_payment_interrupt_cnt_7d,
    count(distinct case when ((event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_payment_interrupt_active_days_7d,
    min(case when ((event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page') and data_date between '20260803' and '20260810' and event_time >= cast('2026-08-03 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_payment_interrupt_recency_hours_7d,
    sum(case when ((event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then 1 else 0 end) as bf_user_payment_interrupt_cnt_30d,
    count(distinct case when ((event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then data_date end) as bf_user_payment_interrupt_active_days_30d,
    min(case when ((event_name like '%pay_error%' or event_name like '%payfail%' or event_name like '%payment%interrupt%' or event_name = 'pay_error_page') and data_date between '20260711' and '20260810' and event_time >= cast('2026-07-11 14:00:00' as timestamp) and event_time < cast('2026-08-10 14:00:00' as timestamp)) then (unix_timestamp(cast('2026-08-10 14:00:00' as timestamp)) - unix_timestamp(event_time)) / 3600.0 end) as bf_user_payment_interrupt_recency_hours_30d
  from source_events
  group by entity_id
),

c1_first as (
  select entity_id, hit_id, event_time, data_date, session_id
  from source_events
  where (event_name like '%_ck' or event_name like '%_clck' or event_name like '%_click' or event_name like '%_but' or event_name like '%_button')
),

c1_hits as (
  select f.entity_id, f.hit_id, f.data_date
  from c1_first f
  join source_events b
    on f.entity_id = b.entity_id
   and coalesce(f.session_id, '') = coalesce(b.session_id, '')
   and unix_timestamp(b.event_time) > unix_timestamp(f.event_time)
   and unix_timestamp(b.event_time) <= unix_timestamp(f.event_time) + 10
   and (b.event_name = 'common_appActivityStatus' or b.event_name = 'app_exit' or b.event_name = 'app_close' or b.event_name = 'app_leave' or b.event_name = 'app_quit')
  group by f.entity_id, f.hit_id, f.data_date
),

c1 as (
  select
    f.entity_id,
    count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_content_click_then_exit_cnt_1d,
    case when count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_content_click_then_exit_rate_1d,
    count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_content_click_then_exit_cnt_7d,
    case when count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_content_click_then_exit_rate_7d,
    count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_content_click_then_exit_cnt_30d,
    case when count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_content_click_then_exit_rate_30d
  from c1_first f
  left join c1_hits h on f.entity_id = h.entity_id and f.hit_id = h.hit_id
  group by f.entity_id
),

c2_first as (
  select entity_id, hit_id, event_time, data_date, session_id
  from source_events
  where (event_name like '%_page' or event_name like '%_page_exp' or event_name like '%_expo' or event_name like '%_exp')
),

c2_hits as (
  select f.entity_id, f.hit_id, f.data_date
  from c2_first f
  join source_events b
    on f.entity_id = b.entity_id
   and coalesce(f.session_id, '') = coalesce(b.session_id, '')
   and unix_timestamp(b.event_time) > unix_timestamp(f.event_time)
   and unix_timestamp(b.event_time) <= unix_timestamp(f.event_time) + 5
   and (b.event_name like '%_back' or b.event_name like '%back%_ck' or b.event_name like '%back%_click' or b.event_name = 'advance_back_clck')
  group by f.entity_id, f.hit_id, f.data_date
),

c2 as (
  select
    f.entity_id,
    count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_page_view_then_back_cnt_1d,
    case when count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_page_view_then_back_rate_1d,
    count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_page_view_then_back_cnt_7d,
    case when count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_page_view_then_back_rate_7d,
    count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_page_view_then_back_cnt_30d,
    case when count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_page_view_then_back_rate_30d
  from c2_first f
  left join c2_hits h on f.entity_id = h.entity_id and f.hit_id = h.hit_id
  group by f.entity_id
),

c3_first as (
  select entity_id, hit_id, event_time, data_date, session_id
  from source_events
  where (event_name like '%detail%_page' or event_name like '%loanDetail%' or event_name like 'loan_%' or event_name = 'myschedule_page')
),

c3_hits as (
  select f.entity_id, f.hit_id, f.data_date
  from c3_first f
  join source_events b
    on f.entity_id = b.entity_id
   and coalesce(f.session_id, '') = coalesce(b.session_id, '')
   and unix_timestamp(b.event_time) > unix_timestamp(f.event_time)
   and unix_timestamp(b.event_time) <= unix_timestamp(f.event_time) + 15
   and (b.event_name = 'common_appActivityStatus' or b.event_name = 'app_background' or b.event_name = 'app_to_background')
  group by f.entity_id, f.hit_id, f.data_date
),

c3 as (
  select
    f.entity_id,
    count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_product_view_then_background_cnt_1d,
    case when count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_product_view_then_background_rate_1d,
    count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_product_view_then_background_cnt_7d,
    case when count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_product_view_then_background_rate_7d,
    count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_product_view_then_background_cnt_30d,
    case when count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_product_view_then_background_rate_30d
  from c3_first f
  left join c3_hits h on f.entity_id = h.entity_id and f.hit_id = h.hit_id
  group by f.entity_id
),

c4_first as (
  select entity_id, hit_id, event_time, data_date, session_id
  from source_events
  where (event_name like '%cashier%' or event_name like '%payMode%' or event_name = 'colse_page' or event_name = 'colse_advance_page')
),

c4_hits as (
  select f.entity_id, f.hit_id, f.data_date
  from c4_first f
  join source_events b
    on f.entity_id = b.entity_id
   and coalesce(f.session_id, '') = coalesce(b.session_id, '')
   and unix_timestamp(b.event_time) > unix_timestamp(f.event_time)
   and unix_timestamp(b.event_time) <= unix_timestamp(f.event_time) + 30
   and (b.event_name = 'common_appActivityStatus' or b.event_name = 'app_exit' or b.event_name = 'app_close' or b.event_name = 'app_leave' or b.event_name = 'app_quit')
  group by f.entity_id, f.hit_id, f.data_date
),

c4 as (
  select
    f.entity_id,
    count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_payment_view_then_exit_cnt_1d,
    case when count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_payment_view_then_exit_rate_1d,
    count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_payment_view_then_exit_cnt_7d,
    case when count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_payment_view_then_exit_rate_7d,
    count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_payment_view_then_exit_cnt_30d,
    case when count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_payment_view_then_exit_rate_30d
  from c4_first f
  left join c4_hits h on f.entity_id = h.entity_id and f.hit_id = h.hit_id
  group by f.entity_id
),

c5_first as (
  select entity_id, hit_id, event_time, data_date, session_id
  from source_events
  where (event_name like '%search%click' or event_name like '%search%_ck' or event_name like '%result%click')
),

c5_hits as (
  select f.entity_id, f.hit_id, f.data_date
  from c5_first f
  join source_events b
    on f.entity_id = b.entity_id
   and coalesce(f.session_id, '') = coalesce(b.session_id, '')
   and unix_timestamp(b.event_time) > unix_timestamp(f.event_time)
   and unix_timestamp(b.event_time) <= unix_timestamp(f.event_time) + 5
   and (b.event_name like '%_back' or b.event_name like '%back%_ck' or b.event_name like '%back%_click' or b.event_name = 'advance_back_clck')
  group by f.entity_id, f.hit_id, f.data_date
),

c5 as (
  select
    f.entity_id,
    count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_search_click_then_quick_back_cnt_1d,
    case when count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_search_click_then_quick_back_rate_1d,
    count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_search_click_then_quick_back_cnt_7d,
    case when count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_search_click_then_quick_back_rate_7d,
    count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_search_click_then_quick_back_cnt_30d,
    case when count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_search_click_then_quick_back_rate_30d
  from c5_first f
  left join c5_hits h on f.entity_id = h.entity_id and f.hit_id = h.hit_id
  group by f.entity_id
),

c6_first as (
  select entity_id, hit_id, event_time, data_date, session_id
  from source_events
  where (event_name like '%confirmLoan%' or event_name like '%confirmloan%' or event_name = 'jrloan_12' or event_name = 'creditReading')
),

c6_hits as (
  select f.entity_id, f.hit_id, f.data_date
  from c6_first f
  join source_events b
    on f.entity_id = b.entity_id
   and coalesce(f.session_id, '') = coalesce(b.session_id, '')
   and unix_timestamp(b.event_time) > unix_timestamp(f.event_time)
   and unix_timestamp(b.event_time) <= unix_timestamp(f.event_time) + 20
   and (b.event_name = 'common_appActivityStatus' or b.event_name = 'app_exit' or b.event_name = 'app_close' or b.event_name = 'app_leave' or b.event_name = 'app_quit')
  group by f.entity_id, f.hit_id, f.data_date
),

c6 as (
  select
    f.entity_id,
    count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_confirmloan_view_then_exit_cnt_1d,
    case when count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_confirmloan_view_then_exit_rate_1d,
    count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_confirmloan_view_then_exit_cnt_7d,
    case when count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_confirmloan_view_then_exit_rate_7d,
    count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_confirmloan_view_then_exit_cnt_30d,
    case when count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_confirmloan_view_then_exit_rate_30d
  from c6_first f
  left join c6_hits h on f.entity_id = h.entity_id and f.hit_id = h.hit_id
  group by f.entity_id
),

c7_first as (
  select entity_id, hit_id, event_time, data_date, session_id
  from source_events
  where (event_name like '%coupon%expo' or event_name like '%coupon%exp' or event_name like '%coupon%page' or event_name like '%coupon%view')
),

c7_hits as (
  select f.entity_id, f.hit_id, f.data_date
  from c7_first f
  join source_events b
    on f.entity_id = b.entity_id
   and coalesce(f.session_id, '') = coalesce(b.session_id, '')
   and unix_timestamp(b.event_time) > unix_timestamp(f.event_time)
   and unix_timestamp(b.event_time) <= unix_timestamp(f.event_time) + 60
   and (b.event_name = 'common_screenshot' or b.event_name = 'screen_shot' or b.event_name = 'screenshot' or b.event_name like '%screenshot%')
  group by f.entity_id, f.hit_id, f.data_date
),

c7 as (
  select
    f.entity_id,
    count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_coupon_view_then_screenshot_cnt_1d,
    case when count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_coupon_view_then_screenshot_rate_1d,
    count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_coupon_view_then_screenshot_cnt_7d,
    case when count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_coupon_view_then_screenshot_rate_7d,
    count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_coupon_view_then_screenshot_cnt_30d,
    case when count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_coupon_view_then_screenshot_rate_30d
  from c7_first f
  left join c7_hits h on f.entity_id = h.entity_id and f.hit_id = h.hit_id
  group by f.entity_id
),

c8_first as (
  select entity_id, hit_id, event_time, data_date, session_id
  from source_events
  where (event_name = 'long_stay' or event_name = 'long_duration' or event_name like '%long%stay%')
),

c8_hits as (
  select f.entity_id, f.hit_id, f.data_date
  from c8_first f
  join source_events b
    on f.entity_id = b.entity_id
   and coalesce(f.session_id, '') = coalesce(b.session_id, '')
   and unix_timestamp(b.event_time) > unix_timestamp(f.event_time)
   and unix_timestamp(b.event_time) <= unix_timestamp(f.event_time) + 60
   and (b.event_name like '%_submit' or b.event_name like '%_sub' or b.event_name like '%_conf_but' or b.event_name like '%confirm%click')
  group by f.entity_id, f.hit_id, f.data_date
),

c8 as (
  select
    f.entity_id,
    count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) - count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_long_stay_without_submit_cnt_1d,
    case when count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) - count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260809' and '20260810' and f.event_time >= cast('2026-08-09 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_long_stay_without_submit_rate_1d,
    count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) - count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_long_stay_without_submit_cnt_7d,
    case when count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) - count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260803' and '20260810' and f.event_time >= cast('2026-08-03 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_long_stay_without_submit_rate_7d,
    count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) - count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end) as bf_user_long_stay_without_submit_cnt_30d,
    case when count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) = 0 then null else cast((count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) - count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then h.hit_id end)) as double) / count(distinct case when f.data_date between '20260711' and '20260810' and f.event_time >= cast('2026-07-11 14:00:00' as timestamp) and f.event_time < cast('2026-08-10 14:00:00' as timestamp) then f.hit_id end) end as bf_user_long_stay_without_submit_rate_30d
  from c8_first f
  left join c8_hits h on f.entity_id = h.entity_id and f.hit_id = h.hit_id
  group by f.entity_id
),

page_duration_source as (
  select
    cast(mid as string) as entity_id,
    cast(data_date as string) as data_date,
    cast(login_hour as int) as login_hour,
    cast(app_duration as double) as app_duration,
    cast(app_operatecnt as double) as app_operatecnt,
    cast(app_quitcnt as double) as app_quitcnt,
    cast(app_sessioncntd as double) as app_sessioncntd,
    cast(cashier_duration as double) as cashier_duration,
    cast(cashier_operatecnt as double) as cashier_operatecnt,
    cast(cashier_quitcnt as double) as cashier_quitcnt,
    cast(cashier_sessioncntd as double) as cashier_sessioncntd,
    cast(confirmloan_page_duration as double) as confirmloan_page_duration,
    cast(confirmloan_page_operatecnt as double) as confirmloan_page_operatecnt,
    cast(confirmloan_page_quitcnt as double) as confirmloan_page_quitcnt,
    cast(confirmloan_page_sessioncntd as double) as confirmloan_page_sessioncntd,
    cast(home_duration as double) as home_duration,
    cast(home_operatecnt as double) as home_operatecnt,
    cast(home_quitcnt as double) as home_quitcnt,
    cast(home_sessioncntd as double) as home_sessioncntd,
    cast(nedzx_duration as double) as nedzx_duration,
    cast(nedzx_operatecnt as double) as nedzx_operatecnt,
    cast(nedzx_quitcnt as double) as nedzx_quitcnt,
    cast(nedzx_sessioncntd as double) as nedzx_sessioncntd,
    cast(onlineservice_duration as double) as onlineservice_duration,
    cast(onlineservice_operatecnt as double) as onlineservice_operatecnt,
    cast(onlineservice_quitcnt as double) as onlineservice_quitcnt,
    cast(onlineservice_sessioncntd as double) as onlineservice_sessioncntd,
    cast(repaying_duration as double) as repaying_duration,
    cast(repaying_operatecnt as double) as repaying_operatecnt,
    cast(repaying_quitcnt as double) as repaying_quitcnt,
    cast(repaying_sessioncntd as double) as repaying_sessioncntd
  from dws.dws_loan_gio_cust_event_mid_page_duration_h
  where cast(data_date as string) between '20260711' and '20260810'
    and (cast(data_date as string) < '20260810' or cast(login_hour as int) <= 13)
    and mid is not null
),

page_features as (
  select
    entity_id,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_duration, 0.0) else 0.0 end) as bf_user_app_duration_sum_sec_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_sessioncntd, 0.0) else 0.0 end) as bf_user_app_session_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_operatecnt, 0.0) else 0.0 end) as bf_user_app_operate_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_quitcnt, 0.0) else 0.0 end) as bf_user_app_quit_cnt_1d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_duration, 0.0) else 0.0 end) as bf_user_app_duration_sum_sec_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_sessioncntd, 0.0) else 0.0 end) as bf_user_app_session_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_operatecnt, 0.0) else 0.0 end) as bf_user_app_operate_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_quitcnt, 0.0) else 0.0 end) as bf_user_app_quit_cnt_7d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_duration, 0.0) else 0.0 end) as bf_user_app_duration_sum_sec_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_sessioncntd, 0.0) else 0.0 end) as bf_user_app_session_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_operatecnt, 0.0) else 0.0 end) as bf_user_app_operate_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(app_quitcnt, 0.0) else 0.0 end) as bf_user_app_quit_cnt_30d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_duration, 0.0) else 0.0 end) as bf_user_home_page_duration_sum_sec_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_sessioncntd, 0.0) else 0.0 end) as bf_user_home_page_session_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_operatecnt, 0.0) else 0.0 end) as bf_user_home_page_operate_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_quitcnt, 0.0) else 0.0 end) as bf_user_home_page_quit_cnt_1d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_duration, 0.0) else 0.0 end) as bf_user_home_page_duration_sum_sec_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_sessioncntd, 0.0) else 0.0 end) as bf_user_home_page_session_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_operatecnt, 0.0) else 0.0 end) as bf_user_home_page_operate_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_quitcnt, 0.0) else 0.0 end) as bf_user_home_page_quit_cnt_7d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_duration, 0.0) else 0.0 end) as bf_user_home_page_duration_sum_sec_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_sessioncntd, 0.0) else 0.0 end) as bf_user_home_page_session_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_operatecnt, 0.0) else 0.0 end) as bf_user_home_page_operate_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(home_quitcnt, 0.0) else 0.0 end) as bf_user_home_page_quit_cnt_30d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_duration, 0.0) else 0.0 end) as bf_user_confirmloan_page_duration_sum_sec_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_sessioncntd, 0.0) else 0.0 end) as bf_user_confirmloan_page_session_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_operatecnt, 0.0) else 0.0 end) as bf_user_confirmloan_page_operate_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_quitcnt, 0.0) else 0.0 end) as bf_user_confirmloan_page_quit_cnt_1d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_duration, 0.0) else 0.0 end) as bf_user_confirmloan_page_duration_sum_sec_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_sessioncntd, 0.0) else 0.0 end) as bf_user_confirmloan_page_session_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_operatecnt, 0.0) else 0.0 end) as bf_user_confirmloan_page_operate_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_quitcnt, 0.0) else 0.0 end) as bf_user_confirmloan_page_quit_cnt_7d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_duration, 0.0) else 0.0 end) as bf_user_confirmloan_page_duration_sum_sec_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_sessioncntd, 0.0) else 0.0 end) as bf_user_confirmloan_page_session_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_operatecnt, 0.0) else 0.0 end) as bf_user_confirmloan_page_operate_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(confirmloan_page_quitcnt, 0.0) else 0.0 end) as bf_user_confirmloan_page_quit_cnt_30d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_duration, 0.0) else 0.0 end) as bf_user_cashier_page_duration_sum_sec_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_sessioncntd, 0.0) else 0.0 end) as bf_user_cashier_page_session_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_operatecnt, 0.0) else 0.0 end) as bf_user_cashier_page_operate_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_quitcnt, 0.0) else 0.0 end) as bf_user_cashier_page_quit_cnt_1d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_duration, 0.0) else 0.0 end) as bf_user_cashier_page_duration_sum_sec_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_sessioncntd, 0.0) else 0.0 end) as bf_user_cashier_page_session_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_operatecnt, 0.0) else 0.0 end) as bf_user_cashier_page_operate_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_quitcnt, 0.0) else 0.0 end) as bf_user_cashier_page_quit_cnt_7d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_duration, 0.0) else 0.0 end) as bf_user_cashier_page_duration_sum_sec_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_sessioncntd, 0.0) else 0.0 end) as bf_user_cashier_page_session_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_operatecnt, 0.0) else 0.0 end) as bf_user_cashier_page_operate_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(cashier_quitcnt, 0.0) else 0.0 end) as bf_user_cashier_page_quit_cnt_30d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_duration, 0.0) else 0.0 end) as bf_user_repaying_page_duration_sum_sec_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_sessioncntd, 0.0) else 0.0 end) as bf_user_repaying_page_session_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_operatecnt, 0.0) else 0.0 end) as bf_user_repaying_page_operate_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_quitcnt, 0.0) else 0.0 end) as bf_user_repaying_page_quit_cnt_1d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_duration, 0.0) else 0.0 end) as bf_user_repaying_page_duration_sum_sec_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_sessioncntd, 0.0) else 0.0 end) as bf_user_repaying_page_session_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_operatecnt, 0.0) else 0.0 end) as bf_user_repaying_page_operate_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_quitcnt, 0.0) else 0.0 end) as bf_user_repaying_page_quit_cnt_7d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_duration, 0.0) else 0.0 end) as bf_user_repaying_page_duration_sum_sec_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_sessioncntd, 0.0) else 0.0 end) as bf_user_repaying_page_session_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_operatecnt, 0.0) else 0.0 end) as bf_user_repaying_page_operate_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(repaying_quitcnt, 0.0) else 0.0 end) as bf_user_repaying_page_quit_cnt_30d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_duration, 0.0) else 0.0 end) as bf_user_quota_center_page_duration_sum_sec_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_sessioncntd, 0.0) else 0.0 end) as bf_user_quota_center_page_session_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_operatecnt, 0.0) else 0.0 end) as bf_user_quota_center_page_operate_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_quitcnt, 0.0) else 0.0 end) as bf_user_quota_center_page_quit_cnt_1d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_duration, 0.0) else 0.0 end) as bf_user_quota_center_page_duration_sum_sec_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_sessioncntd, 0.0) else 0.0 end) as bf_user_quota_center_page_session_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_operatecnt, 0.0) else 0.0 end) as bf_user_quota_center_page_operate_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_quitcnt, 0.0) else 0.0 end) as bf_user_quota_center_page_quit_cnt_7d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_duration, 0.0) else 0.0 end) as bf_user_quota_center_page_duration_sum_sec_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_sessioncntd, 0.0) else 0.0 end) as bf_user_quota_center_page_session_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_operatecnt, 0.0) else 0.0 end) as bf_user_quota_center_page_operate_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(nedzx_quitcnt, 0.0) else 0.0 end) as bf_user_quota_center_page_quit_cnt_30d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_duration, 0.0) else 0.0 end) as bf_user_online_service_page_duration_sum_sec_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_sessioncntd, 0.0) else 0.0 end) as bf_user_online_service_page_session_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_operatecnt, 0.0) else 0.0 end) as bf_user_online_service_page_operate_cnt_1d,
    sum(case when data_date between '20260809' and '20260810' and (data_date > '20260809' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_quitcnt, 0.0) else 0.0 end) as bf_user_online_service_page_quit_cnt_1d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_duration, 0.0) else 0.0 end) as bf_user_online_service_page_duration_sum_sec_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_sessioncntd, 0.0) else 0.0 end) as bf_user_online_service_page_session_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_operatecnt, 0.0) else 0.0 end) as bf_user_online_service_page_operate_cnt_7d,
    sum(case when data_date between '20260803' and '20260810' and (data_date > '20260803' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_quitcnt, 0.0) else 0.0 end) as bf_user_online_service_page_quit_cnt_7d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_duration, 0.0) else 0.0 end) as bf_user_online_service_page_duration_sum_sec_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_sessioncntd, 0.0) else 0.0 end) as bf_user_online_service_page_session_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_operatecnt, 0.0) else 0.0 end) as bf_user_online_service_page_operate_cnt_30d,
    sum(case when data_date between '20260711' and '20260810' and (data_date > '20260711' or login_hour >= 14) and (data_date < '20260810' or login_hour <= 13) then coalesce(onlineservice_quitcnt, 0.0) else 0.0 end) as bf_user_online_service_page_quit_cnt_30d
  from page_duration_source
  group by entity_id
),

entity_base as (
  select entity_id from source_events
  union
  select entity_id from page_duration_source
)
select
  b.entity_id as mid,
  cast('2026-08-10 14:00:00' as timestamp) as feature_time,
  coalesce(e.bf_user_app_login_cnt_1d, 0) as bf_user_app_login_cnt_1d,
  coalesce(e.bf_user_app_login_active_days_1d, 0) as bf_user_app_login_active_days_1d,
  e.bf_user_app_login_recency_hours_1d as bf_user_app_login_recency_hours_1d,
  coalesce(e.bf_user_app_login_cnt_7d, 0) as bf_user_app_login_cnt_7d,
  coalesce(e.bf_user_app_login_active_days_7d, 0) as bf_user_app_login_active_days_7d,
  e.bf_user_app_login_recency_hours_7d as bf_user_app_login_recency_hours_7d,
  coalesce(e.bf_user_app_login_cnt_30d, 0) as bf_user_app_login_cnt_30d,
  coalesce(e.bf_user_app_login_active_days_30d, 0) as bf_user_app_login_active_days_30d,
  e.bf_user_app_login_recency_hours_30d as bf_user_app_login_recency_hours_30d,
  coalesce(e.bf_user_page_view_cnt_1d, 0) as bf_user_page_view_cnt_1d,
  coalesce(e.bf_user_page_view_active_days_1d, 0) as bf_user_page_view_active_days_1d,
  coalesce(e.bf_user_page_view_page_code_cnt_1d, 0) as bf_user_page_view_page_code_cnt_1d,
  e.bf_user_page_view_recency_hours_1d as bf_user_page_view_recency_hours_1d,
  coalesce(e.bf_user_page_view_cnt_7d, 0) as bf_user_page_view_cnt_7d,
  coalesce(e.bf_user_page_view_active_days_7d, 0) as bf_user_page_view_active_days_7d,
  coalesce(e.bf_user_page_view_page_code_cnt_7d, 0) as bf_user_page_view_page_code_cnt_7d,
  e.bf_user_page_view_recency_hours_7d as bf_user_page_view_recency_hours_7d,
  coalesce(e.bf_user_page_view_cnt_30d, 0) as bf_user_page_view_cnt_30d,
  coalesce(e.bf_user_page_view_active_days_30d, 0) as bf_user_page_view_active_days_30d,
  coalesce(e.bf_user_page_view_page_code_cnt_30d, 0) as bf_user_page_view_page_code_cnt_30d,
  e.bf_user_page_view_recency_hours_30d as bf_user_page_view_recency_hours_30d,
  coalesce(e.bf_user_content_click_cnt_1d, 0) as bf_user_content_click_cnt_1d,
  coalesce(e.bf_user_content_click_active_days_1d, 0) as bf_user_content_click_active_days_1d,
  coalesce(e.bf_user_content_click_content_id_cnt_1d, 0) as bf_user_content_click_content_id_cnt_1d,
  e.bf_user_content_click_recency_hours_1d as bf_user_content_click_recency_hours_1d,
  coalesce(e.bf_user_content_click_cnt_7d, 0) as bf_user_content_click_cnt_7d,
  coalesce(e.bf_user_content_click_active_days_7d, 0) as bf_user_content_click_active_days_7d,
  coalesce(e.bf_user_content_click_content_id_cnt_7d, 0) as bf_user_content_click_content_id_cnt_7d,
  e.bf_user_content_click_recency_hours_7d as bf_user_content_click_recency_hours_7d,
  coalesce(e.bf_user_content_click_cnt_30d, 0) as bf_user_content_click_cnt_30d,
  coalesce(e.bf_user_content_click_active_days_30d, 0) as bf_user_content_click_active_days_30d,
  coalesce(e.bf_user_content_click_content_id_cnt_30d, 0) as bf_user_content_click_content_id_cnt_30d,
  e.bf_user_content_click_recency_hours_30d as bf_user_content_click_recency_hours_30d,
  coalesce(e.bf_user_resource_exposure_cnt_1d, 0) as bf_user_resource_exposure_cnt_1d,
  coalesce(e.bf_user_resource_exposure_active_days_1d, 0) as bf_user_resource_exposure_active_days_1d,
  coalesce(e.bf_user_resource_exposure_cnt_7d, 0) as bf_user_resource_exposure_cnt_7d,
  coalesce(e.bf_user_resource_exposure_active_days_7d, 0) as bf_user_resource_exposure_active_days_7d,
  coalesce(e.bf_user_resource_exposure_cnt_30d, 0) as bf_user_resource_exposure_cnt_30d,
  coalesce(e.bf_user_resource_exposure_active_days_30d, 0) as bf_user_resource_exposure_active_days_30d,
  coalesce(e.bf_user_resource_click_cnt_1d, 0) as bf_user_resource_click_cnt_1d,
  coalesce(e.bf_user_resource_click_active_days_1d, 0) as bf_user_resource_click_active_days_1d,
  e.bf_user_resource_click_recency_hours_1d as bf_user_resource_click_recency_hours_1d,
  coalesce(e.bf_user_resource_click_cnt_7d, 0) as bf_user_resource_click_cnt_7d,
  coalesce(e.bf_user_resource_click_active_days_7d, 0) as bf_user_resource_click_active_days_7d,
  e.bf_user_resource_click_recency_hours_7d as bf_user_resource_click_recency_hours_7d,
  coalesce(e.bf_user_resource_click_cnt_30d, 0) as bf_user_resource_click_cnt_30d,
  coalesce(e.bf_user_resource_click_active_days_30d, 0) as bf_user_resource_click_active_days_30d,
  e.bf_user_resource_click_recency_hours_30d as bf_user_resource_click_recency_hours_30d,
  coalesce(e.bf_user_search_cnt_1d, 0) as bf_user_search_cnt_1d,
  coalesce(e.bf_user_search_active_days_1d, 0) as bf_user_search_active_days_1d,
  e.bf_user_search_recency_hours_1d as bf_user_search_recency_hours_1d,
  coalesce(e.bf_user_search_cnt_7d, 0) as bf_user_search_cnt_7d,
  coalesce(e.bf_user_search_active_days_7d, 0) as bf_user_search_active_days_7d,
  e.bf_user_search_recency_hours_7d as bf_user_search_recency_hours_7d,
  coalesce(e.bf_user_search_cnt_30d, 0) as bf_user_search_cnt_30d,
  coalesce(e.bf_user_search_active_days_30d, 0) as bf_user_search_active_days_30d,
  e.bf_user_search_recency_hours_30d as bf_user_search_recency_hours_30d,
  coalesce(e.bf_user_form_submit_cnt_1d, 0) as bf_user_form_submit_cnt_1d,
  coalesce(e.bf_user_form_submit_active_days_1d, 0) as bf_user_form_submit_active_days_1d,
  e.bf_user_form_submit_recency_hours_1d as bf_user_form_submit_recency_hours_1d,
  coalesce(e.bf_user_form_submit_cnt_7d, 0) as bf_user_form_submit_cnt_7d,
  coalesce(e.bf_user_form_submit_active_days_7d, 0) as bf_user_form_submit_active_days_7d,
  e.bf_user_form_submit_recency_hours_7d as bf_user_form_submit_recency_hours_7d,
  coalesce(e.bf_user_form_submit_cnt_30d, 0) as bf_user_form_submit_cnt_30d,
  coalesce(e.bf_user_form_submit_active_days_30d, 0) as bf_user_form_submit_active_days_30d,
  e.bf_user_form_submit_recency_hours_30d as bf_user_form_submit_recency_hours_30d,
  coalesce(e.bf_user_loan_apply_cnt_1d, 0) as bf_user_loan_apply_cnt_1d,
  coalesce(e.bf_user_loan_apply_active_days_1d, 0) as bf_user_loan_apply_active_days_1d,
  e.bf_user_loan_apply_recency_hours_1d as bf_user_loan_apply_recency_hours_1d,
  coalesce(e.bf_user_loan_apply_cnt_7d, 0) as bf_user_loan_apply_cnt_7d,
  coalesce(e.bf_user_loan_apply_active_days_7d, 0) as bf_user_loan_apply_active_days_7d,
  e.bf_user_loan_apply_recency_hours_7d as bf_user_loan_apply_recency_hours_7d,
  coalesce(e.bf_user_loan_apply_cnt_30d, 0) as bf_user_loan_apply_cnt_30d,
  coalesce(e.bf_user_loan_apply_active_days_30d, 0) as bf_user_loan_apply_active_days_30d,
  e.bf_user_loan_apply_recency_hours_30d as bf_user_loan_apply_recency_hours_30d,
  coalesce(e.bf_user_confirmloan_page_view_cnt_1d, 0) as bf_user_confirmloan_page_view_cnt_1d,
  coalesce(e.bf_user_confirmloan_page_view_active_days_1d, 0) as bf_user_confirmloan_page_view_active_days_1d,
  e.bf_user_confirmloan_page_view_recency_hours_1d as bf_user_confirmloan_page_view_recency_hours_1d,
  coalesce(e.bf_user_confirmloan_page_view_cnt_7d, 0) as bf_user_confirmloan_page_view_cnt_7d,
  coalesce(e.bf_user_confirmloan_page_view_active_days_7d, 0) as bf_user_confirmloan_page_view_active_days_7d,
  e.bf_user_confirmloan_page_view_recency_hours_7d as bf_user_confirmloan_page_view_recency_hours_7d,
  coalesce(e.bf_user_confirmloan_page_view_cnt_30d, 0) as bf_user_confirmloan_page_view_cnt_30d,
  coalesce(e.bf_user_confirmloan_page_view_active_days_30d, 0) as bf_user_confirmloan_page_view_active_days_30d,
  e.bf_user_confirmloan_page_view_recency_hours_30d as bf_user_confirmloan_page_view_recency_hours_30d,
  coalesce(e.bf_user_payment_page_view_cnt_1d, 0) as bf_user_payment_page_view_cnt_1d,
  coalesce(e.bf_user_payment_page_view_active_days_1d, 0) as bf_user_payment_page_view_active_days_1d,
  e.bf_user_payment_page_view_recency_hours_1d as bf_user_payment_page_view_recency_hours_1d,
  coalesce(e.bf_user_payment_page_view_cnt_7d, 0) as bf_user_payment_page_view_cnt_7d,
  coalesce(e.bf_user_payment_page_view_active_days_7d, 0) as bf_user_payment_page_view_active_days_7d,
  e.bf_user_payment_page_view_recency_hours_7d as bf_user_payment_page_view_recency_hours_7d,
  coalesce(e.bf_user_payment_page_view_cnt_30d, 0) as bf_user_payment_page_view_cnt_30d,
  coalesce(e.bf_user_payment_page_view_active_days_30d, 0) as bf_user_payment_page_view_active_days_30d,
  e.bf_user_payment_page_view_recency_hours_30d as bf_user_payment_page_view_recency_hours_30d,
  coalesce(e.bf_user_order_submit_cnt_1d, 0) as bf_user_order_submit_cnt_1d,
  coalesce(e.bf_user_order_submit_active_days_1d, 0) as bf_user_order_submit_active_days_1d,
  e.bf_user_order_submit_recency_hours_1d as bf_user_order_submit_recency_hours_1d,
  coalesce(e.bf_user_order_submit_cnt_7d, 0) as bf_user_order_submit_cnt_7d,
  coalesce(e.bf_user_order_submit_active_days_7d, 0) as bf_user_order_submit_active_days_7d,
  e.bf_user_order_submit_recency_hours_7d as bf_user_order_submit_recency_hours_7d,
  coalesce(e.bf_user_order_submit_cnt_30d, 0) as bf_user_order_submit_cnt_30d,
  coalesce(e.bf_user_order_submit_active_days_30d, 0) as bf_user_order_submit_active_days_30d,
  e.bf_user_order_submit_recency_hours_30d as bf_user_order_submit_recency_hours_30d,
  coalesce(e.bf_user_payment_success_cnt_1d, 0) as bf_user_payment_success_cnt_1d,
  coalesce(e.bf_user_payment_success_active_days_1d, 0) as bf_user_payment_success_active_days_1d,
  e.bf_user_payment_success_recency_hours_1d as bf_user_payment_success_recency_hours_1d,
  coalesce(e.bf_user_payment_success_cnt_7d, 0) as bf_user_payment_success_cnt_7d,
  coalesce(e.bf_user_payment_success_active_days_7d, 0) as bf_user_payment_success_active_days_7d,
  e.bf_user_payment_success_recency_hours_7d as bf_user_payment_success_recency_hours_7d,
  coalesce(e.bf_user_payment_success_cnt_30d, 0) as bf_user_payment_success_cnt_30d,
  coalesce(e.bf_user_payment_success_active_days_30d, 0) as bf_user_payment_success_active_days_30d,
  e.bf_user_payment_success_recency_hours_30d as bf_user_payment_success_recency_hours_30d,
  coalesce(e.bf_user_coupon_view_cnt_1d, 0) as bf_user_coupon_view_cnt_1d,
  coalesce(e.bf_user_coupon_view_active_days_1d, 0) as bf_user_coupon_view_active_days_1d,
  e.bf_user_coupon_view_recency_hours_1d as bf_user_coupon_view_recency_hours_1d,
  coalesce(e.bf_user_coupon_view_cnt_7d, 0) as bf_user_coupon_view_cnt_7d,
  coalesce(e.bf_user_coupon_view_active_days_7d, 0) as bf_user_coupon_view_active_days_7d,
  e.bf_user_coupon_view_recency_hours_7d as bf_user_coupon_view_recency_hours_7d,
  coalesce(e.bf_user_coupon_view_cnt_30d, 0) as bf_user_coupon_view_cnt_30d,
  coalesce(e.bf_user_coupon_view_active_days_30d, 0) as bf_user_coupon_view_active_days_30d,
  e.bf_user_coupon_view_recency_hours_30d as bf_user_coupon_view_recency_hours_30d,
  coalesce(e.bf_user_coupon_click_cnt_1d, 0) as bf_user_coupon_click_cnt_1d,
  coalesce(e.bf_user_coupon_click_active_days_1d, 0) as bf_user_coupon_click_active_days_1d,
  e.bf_user_coupon_click_recency_hours_1d as bf_user_coupon_click_recency_hours_1d,
  coalesce(e.bf_user_coupon_click_cnt_7d, 0) as bf_user_coupon_click_cnt_7d,
  coalesce(e.bf_user_coupon_click_active_days_7d, 0) as bf_user_coupon_click_active_days_7d,
  e.bf_user_coupon_click_recency_hours_7d as bf_user_coupon_click_recency_hours_7d,
  coalesce(e.bf_user_coupon_click_cnt_30d, 0) as bf_user_coupon_click_cnt_30d,
  coalesce(e.bf_user_coupon_click_active_days_30d, 0) as bf_user_coupon_click_active_days_30d,
  e.bf_user_coupon_click_recency_hours_30d as bf_user_coupon_click_recency_hours_30d,
  coalesce(e.bf_user_screenshot_cnt_1d, 0) as bf_user_screenshot_cnt_1d,
  coalesce(e.bf_user_screenshot_active_days_1d, 0) as bf_user_screenshot_active_days_1d,
  e.bf_user_screenshot_recency_hours_1d as bf_user_screenshot_recency_hours_1d,
  coalesce(e.bf_user_screenshot_cnt_7d, 0) as bf_user_screenshot_cnt_7d,
  coalesce(e.bf_user_screenshot_active_days_7d, 0) as bf_user_screenshot_active_days_7d,
  e.bf_user_screenshot_recency_hours_7d as bf_user_screenshot_recency_hours_7d,
  coalesce(e.bf_user_screenshot_cnt_30d, 0) as bf_user_screenshot_cnt_30d,
  coalesce(e.bf_user_screenshot_active_days_30d, 0) as bf_user_screenshot_active_days_30d,
  e.bf_user_screenshot_recency_hours_30d as bf_user_screenshot_recency_hours_30d,
  coalesce(e.bf_user_exit_signal_cnt_1d, 0) as bf_user_exit_signal_cnt_1d,
  coalesce(e.bf_user_exit_signal_active_days_1d, 0) as bf_user_exit_signal_active_days_1d,
  e.bf_user_exit_signal_recency_hours_1d as bf_user_exit_signal_recency_hours_1d,
  coalesce(e.bf_user_exit_signal_cnt_7d, 0) as bf_user_exit_signal_cnt_7d,
  coalesce(e.bf_user_exit_signal_active_days_7d, 0) as bf_user_exit_signal_active_days_7d,
  e.bf_user_exit_signal_recency_hours_7d as bf_user_exit_signal_recency_hours_7d,
  coalesce(e.bf_user_exit_signal_cnt_30d, 0) as bf_user_exit_signal_cnt_30d,
  coalesce(e.bf_user_exit_signal_active_days_30d, 0) as bf_user_exit_signal_active_days_30d,
  e.bf_user_exit_signal_recency_hours_30d as bf_user_exit_signal_recency_hours_30d,
  coalesce(e.bf_user_friction_signal_cnt_1d, 0) as bf_user_friction_signal_cnt_1d,
  coalesce(e.bf_user_friction_signal_active_days_1d, 0) as bf_user_friction_signal_active_days_1d,
  e.bf_user_friction_signal_recency_hours_1d as bf_user_friction_signal_recency_hours_1d,
  coalesce(e.bf_user_friction_signal_cnt_7d, 0) as bf_user_friction_signal_cnt_7d,
  coalesce(e.bf_user_friction_signal_active_days_7d, 0) as bf_user_friction_signal_active_days_7d,
  e.bf_user_friction_signal_recency_hours_7d as bf_user_friction_signal_recency_hours_7d,
  coalesce(e.bf_user_friction_signal_cnt_30d, 0) as bf_user_friction_signal_cnt_30d,
  coalesce(e.bf_user_friction_signal_active_days_30d, 0) as bf_user_friction_signal_active_days_30d,
  e.bf_user_friction_signal_recency_hours_30d as bf_user_friction_signal_recency_hours_30d,
  coalesce(e.bf_user_engagement_signal_cnt_1d, 0) as bf_user_engagement_signal_cnt_1d,
  coalesce(e.bf_user_engagement_signal_active_days_1d, 0) as bf_user_engagement_signal_active_days_1d,
  e.bf_user_engagement_signal_recency_hours_1d as bf_user_engagement_signal_recency_hours_1d,
  coalesce(e.bf_user_engagement_signal_cnt_7d, 0) as bf_user_engagement_signal_cnt_7d,
  coalesce(e.bf_user_engagement_signal_active_days_7d, 0) as bf_user_engagement_signal_active_days_7d,
  e.bf_user_engagement_signal_recency_hours_7d as bf_user_engagement_signal_recency_hours_7d,
  coalesce(e.bf_user_engagement_signal_cnt_30d, 0) as bf_user_engagement_signal_cnt_30d,
  coalesce(e.bf_user_engagement_signal_active_days_30d, 0) as bf_user_engagement_signal_active_days_30d,
  e.bf_user_engagement_signal_recency_hours_30d as bf_user_engagement_signal_recency_hours_30d,
  coalesce(e.bf_user_hesitation_signal_cnt_1d, 0) as bf_user_hesitation_signal_cnt_1d,
  coalesce(e.bf_user_hesitation_signal_active_days_1d, 0) as bf_user_hesitation_signal_active_days_1d,
  e.bf_user_hesitation_signal_recency_hours_1d as bf_user_hesitation_signal_recency_hours_1d,
  coalesce(e.bf_user_hesitation_signal_cnt_7d, 0) as bf_user_hesitation_signal_cnt_7d,
  coalesce(e.bf_user_hesitation_signal_active_days_7d, 0) as bf_user_hesitation_signal_active_days_7d,
  e.bf_user_hesitation_signal_recency_hours_7d as bf_user_hesitation_signal_recency_hours_7d,
  coalesce(e.bf_user_hesitation_signal_cnt_30d, 0) as bf_user_hesitation_signal_cnt_30d,
  coalesce(e.bf_user_hesitation_signal_active_days_30d, 0) as bf_user_hesitation_signal_active_days_30d,
  e.bf_user_hesitation_signal_recency_hours_30d as bf_user_hesitation_signal_recency_hours_30d,
  coalesce(e.bf_user_page_back_cnt_1d, 0) as bf_user_page_back_cnt_1d,
  coalesce(e.bf_user_page_back_active_days_1d, 0) as bf_user_page_back_active_days_1d,
  e.bf_user_page_back_recency_hours_1d as bf_user_page_back_recency_hours_1d,
  coalesce(e.bf_user_page_back_cnt_7d, 0) as bf_user_page_back_cnt_7d,
  coalesce(e.bf_user_page_back_active_days_7d, 0) as bf_user_page_back_active_days_7d,
  e.bf_user_page_back_recency_hours_7d as bf_user_page_back_recency_hours_7d,
  coalesce(e.bf_user_page_back_cnt_30d, 0) as bf_user_page_back_cnt_30d,
  coalesce(e.bf_user_page_back_active_days_30d, 0) as bf_user_page_back_active_days_30d,
  e.bf_user_page_back_recency_hours_30d as bf_user_page_back_recency_hours_30d,
  coalesce(e.bf_user_app_background_cnt_1d, 0) as bf_user_app_background_cnt_1d,
  coalesce(e.bf_user_app_background_active_days_1d, 0) as bf_user_app_background_active_days_1d,
  e.bf_user_app_background_recency_hours_1d as bf_user_app_background_recency_hours_1d,
  coalesce(e.bf_user_app_background_cnt_7d, 0) as bf_user_app_background_cnt_7d,
  coalesce(e.bf_user_app_background_active_days_7d, 0) as bf_user_app_background_active_days_7d,
  e.bf_user_app_background_recency_hours_7d as bf_user_app_background_recency_hours_7d,
  coalesce(e.bf_user_app_background_cnt_30d, 0) as bf_user_app_background_cnt_30d,
  coalesce(e.bf_user_app_background_active_days_30d, 0) as bf_user_app_background_active_days_30d,
  e.bf_user_app_background_recency_hours_30d as bf_user_app_background_recency_hours_30d,
  coalesce(e.bf_user_page_scroll_cnt_1d, 0) as bf_user_page_scroll_cnt_1d,
  e.bf_user_page_scroll_scroll_depth_max_1d as bf_user_page_scroll_scroll_depth_max_1d,
  e.bf_user_page_scroll_scroll_depth_avg_1d as bf_user_page_scroll_scroll_depth_avg_1d,
  coalesce(e.bf_user_page_scroll_cnt_7d, 0) as bf_user_page_scroll_cnt_7d,
  e.bf_user_page_scroll_scroll_depth_max_7d as bf_user_page_scroll_scroll_depth_max_7d,
  e.bf_user_page_scroll_scroll_depth_avg_7d as bf_user_page_scroll_scroll_depth_avg_7d,
  coalesce(e.bf_user_page_scroll_cnt_30d, 0) as bf_user_page_scroll_cnt_30d,
  e.bf_user_page_scroll_scroll_depth_max_30d as bf_user_page_scroll_scroll_depth_max_30d,
  e.bf_user_page_scroll_scroll_depth_avg_30d as bf_user_page_scroll_scroll_depth_avg_30d,
  coalesce(e.bf_user_long_stay_cnt_1d, 0) as bf_user_long_stay_cnt_1d,
  e.bf_user_long_stay_duration_sec_avg_1d as bf_user_long_stay_duration_sec_avg_1d,
  e.bf_user_long_stay_duration_sec_max_1d as bf_user_long_stay_duration_sec_max_1d,
  coalesce(e.bf_user_long_stay_cnt_7d, 0) as bf_user_long_stay_cnt_7d,
  e.bf_user_long_stay_duration_sec_avg_7d as bf_user_long_stay_duration_sec_avg_7d,
  e.bf_user_long_stay_duration_sec_max_7d as bf_user_long_stay_duration_sec_max_7d,
  coalesce(e.bf_user_long_stay_cnt_30d, 0) as bf_user_long_stay_cnt_30d,
  e.bf_user_long_stay_duration_sec_avg_30d as bf_user_long_stay_duration_sec_avg_30d,
  e.bf_user_long_stay_duration_sec_max_30d as bf_user_long_stay_duration_sec_max_30d,
  coalesce(e.bf_user_idle_timeout_cnt_1d, 0) as bf_user_idle_timeout_cnt_1d,
  coalesce(e.bf_user_idle_timeout_idle_duration_sec_sum_1d, 0.0) as bf_user_idle_timeout_idle_duration_sec_sum_1d,
  e.bf_user_idle_timeout_idle_duration_sec_max_1d as bf_user_idle_timeout_idle_duration_sec_max_1d,
  coalesce(e.bf_user_idle_timeout_cnt_7d, 0) as bf_user_idle_timeout_cnt_7d,
  coalesce(e.bf_user_idle_timeout_idle_duration_sec_sum_7d, 0.0) as bf_user_idle_timeout_idle_duration_sec_sum_7d,
  e.bf_user_idle_timeout_idle_duration_sec_max_7d as bf_user_idle_timeout_idle_duration_sec_max_7d,
  coalesce(e.bf_user_idle_timeout_cnt_30d, 0) as bf_user_idle_timeout_cnt_30d,
  coalesce(e.bf_user_idle_timeout_idle_duration_sec_sum_30d, 0.0) as bf_user_idle_timeout_idle_duration_sec_sum_30d,
  e.bf_user_idle_timeout_idle_duration_sec_max_30d as bf_user_idle_timeout_idle_duration_sec_max_30d,
  coalesce(e.bf_user_payment_interrupt_cnt_1d, 0) as bf_user_payment_interrupt_cnt_1d,
  coalesce(e.bf_user_payment_interrupt_active_days_1d, 0) as bf_user_payment_interrupt_active_days_1d,
  e.bf_user_payment_interrupt_recency_hours_1d as bf_user_payment_interrupt_recency_hours_1d,
  coalesce(e.bf_user_payment_interrupt_cnt_7d, 0) as bf_user_payment_interrupt_cnt_7d,
  coalesce(e.bf_user_payment_interrupt_active_days_7d, 0) as bf_user_payment_interrupt_active_days_7d,
  e.bf_user_payment_interrupt_recency_hours_7d as bf_user_payment_interrupt_recency_hours_7d,
  coalesce(e.bf_user_payment_interrupt_cnt_30d, 0) as bf_user_payment_interrupt_cnt_30d,
  coalesce(e.bf_user_payment_interrupt_active_days_30d, 0) as bf_user_payment_interrupt_active_days_30d,
  e.bf_user_payment_interrupt_recency_hours_30d as bf_user_payment_interrupt_recency_hours_30d,
  coalesce(c1.bf_user_content_click_then_exit_cnt_1d, 0) as bf_user_content_click_then_exit_cnt_1d,
  c1.bf_user_content_click_then_exit_rate_1d as bf_user_content_click_then_exit_rate_1d,
  coalesce(c1.bf_user_content_click_then_exit_cnt_7d, 0) as bf_user_content_click_then_exit_cnt_7d,
  c1.bf_user_content_click_then_exit_rate_7d as bf_user_content_click_then_exit_rate_7d,
  coalesce(c1.bf_user_content_click_then_exit_cnt_30d, 0) as bf_user_content_click_then_exit_cnt_30d,
  c1.bf_user_content_click_then_exit_rate_30d as bf_user_content_click_then_exit_rate_30d,
  coalesce(c2.bf_user_page_view_then_back_cnt_1d, 0) as bf_user_page_view_then_back_cnt_1d,
  c2.bf_user_page_view_then_back_rate_1d as bf_user_page_view_then_back_rate_1d,
  coalesce(c2.bf_user_page_view_then_back_cnt_7d, 0) as bf_user_page_view_then_back_cnt_7d,
  c2.bf_user_page_view_then_back_rate_7d as bf_user_page_view_then_back_rate_7d,
  coalesce(c2.bf_user_page_view_then_back_cnt_30d, 0) as bf_user_page_view_then_back_cnt_30d,
  c2.bf_user_page_view_then_back_rate_30d as bf_user_page_view_then_back_rate_30d,
  coalesce(c3.bf_user_product_view_then_background_cnt_1d, 0) as bf_user_product_view_then_background_cnt_1d,
  c3.bf_user_product_view_then_background_rate_1d as bf_user_product_view_then_background_rate_1d,
  coalesce(c3.bf_user_product_view_then_background_cnt_7d, 0) as bf_user_product_view_then_background_cnt_7d,
  c3.bf_user_product_view_then_background_rate_7d as bf_user_product_view_then_background_rate_7d,
  coalesce(c3.bf_user_product_view_then_background_cnt_30d, 0) as bf_user_product_view_then_background_cnt_30d,
  c3.bf_user_product_view_then_background_rate_30d as bf_user_product_view_then_background_rate_30d,
  coalesce(c4.bf_user_payment_view_then_exit_cnt_1d, 0) as bf_user_payment_view_then_exit_cnt_1d,
  c4.bf_user_payment_view_then_exit_rate_1d as bf_user_payment_view_then_exit_rate_1d,
  coalesce(c4.bf_user_payment_view_then_exit_cnt_7d, 0) as bf_user_payment_view_then_exit_cnt_7d,
  c4.bf_user_payment_view_then_exit_rate_7d as bf_user_payment_view_then_exit_rate_7d,
  coalesce(c4.bf_user_payment_view_then_exit_cnt_30d, 0) as bf_user_payment_view_then_exit_cnt_30d,
  c4.bf_user_payment_view_then_exit_rate_30d as bf_user_payment_view_then_exit_rate_30d,
  coalesce(c5.bf_user_search_click_then_quick_back_cnt_1d, 0) as bf_user_search_click_then_quick_back_cnt_1d,
  c5.bf_user_search_click_then_quick_back_rate_1d as bf_user_search_click_then_quick_back_rate_1d,
  coalesce(c5.bf_user_search_click_then_quick_back_cnt_7d, 0) as bf_user_search_click_then_quick_back_cnt_7d,
  c5.bf_user_search_click_then_quick_back_rate_7d as bf_user_search_click_then_quick_back_rate_7d,
  coalesce(c5.bf_user_search_click_then_quick_back_cnt_30d, 0) as bf_user_search_click_then_quick_back_cnt_30d,
  c5.bf_user_search_click_then_quick_back_rate_30d as bf_user_search_click_then_quick_back_rate_30d,
  coalesce(c6.bf_user_confirmloan_view_then_exit_cnt_1d, 0) as bf_user_confirmloan_view_then_exit_cnt_1d,
  c6.bf_user_confirmloan_view_then_exit_rate_1d as bf_user_confirmloan_view_then_exit_rate_1d,
  coalesce(c6.bf_user_confirmloan_view_then_exit_cnt_7d, 0) as bf_user_confirmloan_view_then_exit_cnt_7d,
  c6.bf_user_confirmloan_view_then_exit_rate_7d as bf_user_confirmloan_view_then_exit_rate_7d,
  coalesce(c6.bf_user_confirmloan_view_then_exit_cnt_30d, 0) as bf_user_confirmloan_view_then_exit_cnt_30d,
  c6.bf_user_confirmloan_view_then_exit_rate_30d as bf_user_confirmloan_view_then_exit_rate_30d,
  coalesce(c7.bf_user_coupon_view_then_screenshot_cnt_1d, 0) as bf_user_coupon_view_then_screenshot_cnt_1d,
  c7.bf_user_coupon_view_then_screenshot_rate_1d as bf_user_coupon_view_then_screenshot_rate_1d,
  coalesce(c7.bf_user_coupon_view_then_screenshot_cnt_7d, 0) as bf_user_coupon_view_then_screenshot_cnt_7d,
  c7.bf_user_coupon_view_then_screenshot_rate_7d as bf_user_coupon_view_then_screenshot_rate_7d,
  coalesce(c7.bf_user_coupon_view_then_screenshot_cnt_30d, 0) as bf_user_coupon_view_then_screenshot_cnt_30d,
  c7.bf_user_coupon_view_then_screenshot_rate_30d as bf_user_coupon_view_then_screenshot_rate_30d,
  coalesce(c8.bf_user_long_stay_without_submit_cnt_1d, 0) as bf_user_long_stay_without_submit_cnt_1d,
  c8.bf_user_long_stay_without_submit_rate_1d as bf_user_long_stay_without_submit_rate_1d,
  coalesce(c8.bf_user_long_stay_without_submit_cnt_7d, 0) as bf_user_long_stay_without_submit_cnt_7d,
  c8.bf_user_long_stay_without_submit_rate_7d as bf_user_long_stay_without_submit_rate_7d,
  coalesce(c8.bf_user_long_stay_without_submit_cnt_30d, 0) as bf_user_long_stay_without_submit_cnt_30d,
  c8.bf_user_long_stay_without_submit_rate_30d as bf_user_long_stay_without_submit_rate_30d,
  coalesce(p.bf_user_app_duration_sum_sec_1d, 0.0) as bf_user_app_duration_sum_sec_1d,
  coalesce(p.bf_user_app_session_cnt_1d, 0.0) as bf_user_app_session_cnt_1d,
  coalesce(p.bf_user_app_operate_cnt_1d, 0.0) as bf_user_app_operate_cnt_1d,
  coalesce(p.bf_user_app_quit_cnt_1d, 0.0) as bf_user_app_quit_cnt_1d,
  coalesce(p.bf_user_app_duration_sum_sec_7d, 0.0) as bf_user_app_duration_sum_sec_7d,
  coalesce(p.bf_user_app_session_cnt_7d, 0.0) as bf_user_app_session_cnt_7d,
  coalesce(p.bf_user_app_operate_cnt_7d, 0.0) as bf_user_app_operate_cnt_7d,
  coalesce(p.bf_user_app_quit_cnt_7d, 0.0) as bf_user_app_quit_cnt_7d,
  coalesce(p.bf_user_app_duration_sum_sec_30d, 0.0) as bf_user_app_duration_sum_sec_30d,
  coalesce(p.bf_user_app_session_cnt_30d, 0.0) as bf_user_app_session_cnt_30d,
  coalesce(p.bf_user_app_operate_cnt_30d, 0.0) as bf_user_app_operate_cnt_30d,
  coalesce(p.bf_user_app_quit_cnt_30d, 0.0) as bf_user_app_quit_cnt_30d,
  coalesce(p.bf_user_home_page_duration_sum_sec_1d, 0.0) as bf_user_home_page_duration_sum_sec_1d,
  coalesce(p.bf_user_home_page_session_cnt_1d, 0.0) as bf_user_home_page_session_cnt_1d,
  coalesce(p.bf_user_home_page_operate_cnt_1d, 0.0) as bf_user_home_page_operate_cnt_1d,
  coalesce(p.bf_user_home_page_quit_cnt_1d, 0.0) as bf_user_home_page_quit_cnt_1d,
  coalesce(p.bf_user_home_page_duration_sum_sec_7d, 0.0) as bf_user_home_page_duration_sum_sec_7d,
  coalesce(p.bf_user_home_page_session_cnt_7d, 0.0) as bf_user_home_page_session_cnt_7d,
  coalesce(p.bf_user_home_page_operate_cnt_7d, 0.0) as bf_user_home_page_operate_cnt_7d,
  coalesce(p.bf_user_home_page_quit_cnt_7d, 0.0) as bf_user_home_page_quit_cnt_7d,
  coalesce(p.bf_user_home_page_duration_sum_sec_30d, 0.0) as bf_user_home_page_duration_sum_sec_30d,
  coalesce(p.bf_user_home_page_session_cnt_30d, 0.0) as bf_user_home_page_session_cnt_30d,
  coalesce(p.bf_user_home_page_operate_cnt_30d, 0.0) as bf_user_home_page_operate_cnt_30d,
  coalesce(p.bf_user_home_page_quit_cnt_30d, 0.0) as bf_user_home_page_quit_cnt_30d,
  coalesce(p.bf_user_confirmloan_page_duration_sum_sec_1d, 0.0) as bf_user_confirmloan_page_duration_sum_sec_1d,
  coalesce(p.bf_user_confirmloan_page_session_cnt_1d, 0.0) as bf_user_confirmloan_page_session_cnt_1d,
  coalesce(p.bf_user_confirmloan_page_operate_cnt_1d, 0.0) as bf_user_confirmloan_page_operate_cnt_1d,
  coalesce(p.bf_user_confirmloan_page_quit_cnt_1d, 0.0) as bf_user_confirmloan_page_quit_cnt_1d,
  coalesce(p.bf_user_confirmloan_page_duration_sum_sec_7d, 0.0) as bf_user_confirmloan_page_duration_sum_sec_7d,
  coalesce(p.bf_user_confirmloan_page_session_cnt_7d, 0.0) as bf_user_confirmloan_page_session_cnt_7d,
  coalesce(p.bf_user_confirmloan_page_operate_cnt_7d, 0.0) as bf_user_confirmloan_page_operate_cnt_7d,
  coalesce(p.bf_user_confirmloan_page_quit_cnt_7d, 0.0) as bf_user_confirmloan_page_quit_cnt_7d,
  coalesce(p.bf_user_confirmloan_page_duration_sum_sec_30d, 0.0) as bf_user_confirmloan_page_duration_sum_sec_30d,
  coalesce(p.bf_user_confirmloan_page_session_cnt_30d, 0.0) as bf_user_confirmloan_page_session_cnt_30d,
  coalesce(p.bf_user_confirmloan_page_operate_cnt_30d, 0.0) as bf_user_confirmloan_page_operate_cnt_30d,
  coalesce(p.bf_user_confirmloan_page_quit_cnt_30d, 0.0) as bf_user_confirmloan_page_quit_cnt_30d,
  coalesce(p.bf_user_cashier_page_duration_sum_sec_1d, 0.0) as bf_user_cashier_page_duration_sum_sec_1d,
  coalesce(p.bf_user_cashier_page_session_cnt_1d, 0.0) as bf_user_cashier_page_session_cnt_1d,
  coalesce(p.bf_user_cashier_page_operate_cnt_1d, 0.0) as bf_user_cashier_page_operate_cnt_1d,
  coalesce(p.bf_user_cashier_page_quit_cnt_1d, 0.0) as bf_user_cashier_page_quit_cnt_1d,
  coalesce(p.bf_user_cashier_page_duration_sum_sec_7d, 0.0) as bf_user_cashier_page_duration_sum_sec_7d,
  coalesce(p.bf_user_cashier_page_session_cnt_7d, 0.0) as bf_user_cashier_page_session_cnt_7d,
  coalesce(p.bf_user_cashier_page_operate_cnt_7d, 0.0) as bf_user_cashier_page_operate_cnt_7d,
  coalesce(p.bf_user_cashier_page_quit_cnt_7d, 0.0) as bf_user_cashier_page_quit_cnt_7d,
  coalesce(p.bf_user_cashier_page_duration_sum_sec_30d, 0.0) as bf_user_cashier_page_duration_sum_sec_30d,
  coalesce(p.bf_user_cashier_page_session_cnt_30d, 0.0) as bf_user_cashier_page_session_cnt_30d,
  coalesce(p.bf_user_cashier_page_operate_cnt_30d, 0.0) as bf_user_cashier_page_operate_cnt_30d,
  coalesce(p.bf_user_cashier_page_quit_cnt_30d, 0.0) as bf_user_cashier_page_quit_cnt_30d,
  coalesce(p.bf_user_repaying_page_duration_sum_sec_1d, 0.0) as bf_user_repaying_page_duration_sum_sec_1d,
  coalesce(p.bf_user_repaying_page_session_cnt_1d, 0.0) as bf_user_repaying_page_session_cnt_1d,
  coalesce(p.bf_user_repaying_page_operate_cnt_1d, 0.0) as bf_user_repaying_page_operate_cnt_1d,
  coalesce(p.bf_user_repaying_page_quit_cnt_1d, 0.0) as bf_user_repaying_page_quit_cnt_1d,
  coalesce(p.bf_user_repaying_page_duration_sum_sec_7d, 0.0) as bf_user_repaying_page_duration_sum_sec_7d,
  coalesce(p.bf_user_repaying_page_session_cnt_7d, 0.0) as bf_user_repaying_page_session_cnt_7d,
  coalesce(p.bf_user_repaying_page_operate_cnt_7d, 0.0) as bf_user_repaying_page_operate_cnt_7d,
  coalesce(p.bf_user_repaying_page_quit_cnt_7d, 0.0) as bf_user_repaying_page_quit_cnt_7d,
  coalesce(p.bf_user_repaying_page_duration_sum_sec_30d, 0.0) as bf_user_repaying_page_duration_sum_sec_30d,
  coalesce(p.bf_user_repaying_page_session_cnt_30d, 0.0) as bf_user_repaying_page_session_cnt_30d,
  coalesce(p.bf_user_repaying_page_operate_cnt_30d, 0.0) as bf_user_repaying_page_operate_cnt_30d,
  coalesce(p.bf_user_repaying_page_quit_cnt_30d, 0.0) as bf_user_repaying_page_quit_cnt_30d,
  coalesce(p.bf_user_quota_center_page_duration_sum_sec_1d, 0.0) as bf_user_quota_center_page_duration_sum_sec_1d,
  coalesce(p.bf_user_quota_center_page_session_cnt_1d, 0.0) as bf_user_quota_center_page_session_cnt_1d,
  coalesce(p.bf_user_quota_center_page_operate_cnt_1d, 0.0) as bf_user_quota_center_page_operate_cnt_1d,
  coalesce(p.bf_user_quota_center_page_quit_cnt_1d, 0.0) as bf_user_quota_center_page_quit_cnt_1d,
  coalesce(p.bf_user_quota_center_page_duration_sum_sec_7d, 0.0) as bf_user_quota_center_page_duration_sum_sec_7d,
  coalesce(p.bf_user_quota_center_page_session_cnt_7d, 0.0) as bf_user_quota_center_page_session_cnt_7d,
  coalesce(p.bf_user_quota_center_page_operate_cnt_7d, 0.0) as bf_user_quota_center_page_operate_cnt_7d,
  coalesce(p.bf_user_quota_center_page_quit_cnt_7d, 0.0) as bf_user_quota_center_page_quit_cnt_7d,
  coalesce(p.bf_user_quota_center_page_duration_sum_sec_30d, 0.0) as bf_user_quota_center_page_duration_sum_sec_30d,
  coalesce(p.bf_user_quota_center_page_session_cnt_30d, 0.0) as bf_user_quota_center_page_session_cnt_30d,
  coalesce(p.bf_user_quota_center_page_operate_cnt_30d, 0.0) as bf_user_quota_center_page_operate_cnt_30d,
  coalesce(p.bf_user_quota_center_page_quit_cnt_30d, 0.0) as bf_user_quota_center_page_quit_cnt_30d,
  coalesce(p.bf_user_online_service_page_duration_sum_sec_1d, 0.0) as bf_user_online_service_page_duration_sum_sec_1d,
  coalesce(p.bf_user_online_service_page_session_cnt_1d, 0.0) as bf_user_online_service_page_session_cnt_1d,
  coalesce(p.bf_user_online_service_page_operate_cnt_1d, 0.0) as bf_user_online_service_page_operate_cnt_1d,
  coalesce(p.bf_user_online_service_page_quit_cnt_1d, 0.0) as bf_user_online_service_page_quit_cnt_1d,
  coalesce(p.bf_user_online_service_page_duration_sum_sec_7d, 0.0) as bf_user_online_service_page_duration_sum_sec_7d,
  coalesce(p.bf_user_online_service_page_session_cnt_7d, 0.0) as bf_user_online_service_page_session_cnt_7d,
  coalesce(p.bf_user_online_service_page_operate_cnt_7d, 0.0) as bf_user_online_service_page_operate_cnt_7d,
  coalesce(p.bf_user_online_service_page_quit_cnt_7d, 0.0) as bf_user_online_service_page_quit_cnt_7d,
  coalesce(p.bf_user_online_service_page_duration_sum_sec_30d, 0.0) as bf_user_online_service_page_duration_sum_sec_30d,
  coalesce(p.bf_user_online_service_page_session_cnt_30d, 0.0) as bf_user_online_service_page_session_cnt_30d,
  coalesce(p.bf_user_online_service_page_operate_cnt_30d, 0.0) as bf_user_online_service_page_operate_cnt_30d,
  coalesce(p.bf_user_online_service_page_quit_cnt_30d, 0.0) as bf_user_online_service_page_quit_cnt_30d
from entity_base b
left join event_features e on b.entity_id = e.entity_id
left join c1 c1 on b.entity_id = c1.entity_id
left join c2 c2 on b.entity_id = c2.entity_id
left join c3 c3 on b.entity_id = c3.entity_id
left join c4 c4 on b.entity_id = c4.entity_id
left join c5 c5 on b.entity_id = c5.entity_id
left join c6 c6 on b.entity_id = c6.entity_id
left join c7 c7 on b.entity_id = c7.entity_id
left join c8 c8 on b.entity_id = c8.entity_id
left join page_features p on b.entity_id = p.entity_id
;
