# Ontopo Appointments tools

Tools that work in a place take `place_id` only when the person works in more than one. Tools that take an `appointment_id` or a `customer_id` know the place from it. Reading tools take `language` (`he` or `en`).

## The place and its setup

| Tool | Use it to |
| --- | --- |
| `list_places` | See where you can work: accounts, your role in each, and places with their ids, requests waiting and unread conversations. `search` finds one by name. |
| `get_setup` | Read one place: details, `today` and `time_now`, `opening_hours` (by day: `sun` … `sat`, each a list of `"HH:mm-HH:mm"`), `booking_rules`, `services` (id, length, pause after, price, active) and `staff` (id, the services they do, their hours, `customers_can_pick`, `is_you`). |
| `update_place` | Owner. Change `opening_hours` (days left out stay), `kind`, `address`, `phone`, and the booking rules: `slot_minutes`, `min_notice_minutes`, `max_days_ahead`, `cancel_hours`, `auto_confirm`, `reminder_hours`. |
| `add_service` | Owner. `name` (`{en, he}`), `duration_minutes`, `price`; optional `group`, `description`, `pause_after_minutes`, `active`. |
| `update_service` | Owner. Only what you give changes. `active: false` stops offering it. |
| `remove_service` | Owner. For good; booked appointments keep it. |
| `add_staff` | Owner. `name`; optional `title`, `service_ids` (or `does_all_services`), `customers_can_pick`, `color`. Starts on the opening hours. |
| `update_staff` | Owner. Only what you give changes. `active: false` for someone who left. |
| `remove_staff` | Owner. Only someone who was never booked. |

## The calendar

| Tool | Use it to |
| --- | --- |
| `get_calendar` | See days `from` … `to` (default today, at most 31): for each staff member `works` (the hours that day, after time off and extra hours), `time_off` and `extra_hours` with ids, and `appointments` in order. `staff_id` narrows; `include_cancelled` adds cancelled ones. Also `waiting_for_the_place`. |
| `find_free_times` | Start times at which `service_ids` fit, for `staff_id` or anyone who does them, `from` a day for `days` (default 3, at most 14). `free` is a list of ranges on the grid: `"09:00-11:30"` is every `every_minutes` step in it, `"13:15"` one time. `appointment_id` when moving one. |
| `set_working_hours` | Manager. A staff member's usual week: `follows_opening_hours: true`, or `hours` by day (days left out stay). |
| `add_time_off` | Close a `date` (or `date` … `to_date`) for `staff_id`, or for the whole place when left out. Whole day, or `start_time` + `end_time`. Returns `change_ids` and `still_booked`: appointments inside it, which stay booked. |
| `add_extra_hours` | Open `start_time` … `end_time` on a date outside the usual week. |
| `remove_schedule_change` | Undo one time off or extra hours entry by `change_id`. |

## Appointments

| Tool | Notes |
| --- | --- |
| `list_appointments` | A page at a time, by `from`, `to`, `staff_id`, `customer_id`, `status`. `waiting: true` returns `requests_to_answer` and `visits_to_close` instead. Pass `next_cursor` back as `cursor`. |
| `get_appointment` | One appointment in full, its customer (with `free_text`) and whether the customer can still change it alone. |
| `book_appointment` | `customer_id` or `customer` `{name, phone, language?}`; `service_ids`, `staff_id`, `date`, `start_time`. Optional `duration_minutes`, `price`, `note`, `notify` (default true), `force`. Returns the appointment, `customer_told` and `warnings` when forced. |
| `reschedule_appointment` | Any of `date`, `start_time`, `staff_id`, `service_ids`, `duration_minutes`, `price`; `force`, `notify`. REQUESTED or BOOKED only. |
| `cancel_appointment` | `reason` (internal), `notify`. REQUESTED or BOOKED only. |
| `confirm_request` | REQUESTED → BOOKED; the customer gets the confirmation. |
| `decline_request` | REQUESTED → CANCELLED; the customer is offered another time. |
| `complete_appointment` | BOOKED → DONE, on its day or later. `amount` (default the price; 0 for nothing taken), `method` CASH, CARD, TRANSFER or OTHER. |
| `mark_no_show` | BOOKED → NO_SHOW, once the start time has passed. |
| `reopen_appointment` | DONE, NO_SHOW or CANCELLED → BOOKED; a recorded payment is removed. `force` when the time no longer fits. |
| `set_appointment_note` | The team's note; empty removes it. |

## Customers

| Tool | Notes |
| --- | --- |
| `list_customers` | A page at a time. `search` by name, phone (any form) or email; `upcoming: true` for those with a visit ahead. Each: next and last visit, visits, `did_not_come`, `spent`, unread messages. |
| `get_customer` | Details, `notes`, `usual_staff`, numbers, `free_text`, `their_page_path` and their appointments, newest first. |
| `create_customer` | `name`, `phone`; optional `email`, `language`, `notes`. One per phone number. |
| `update_customer` | Any of the same, and `usual_staff_id` (`null` clears). `notes` replaces the whole note. |

## Conversations

| Tool | Notes |
| --- | --- |
| `list_conversations` | The inbox, newest first. `unread: true` for those waiting for an answer; `search`. Each: last message, unread count, next visit, `free_text`. |
| `list_messages` | One conversation, oldest first (`limit`, default 50): `from` customer, place or note; `by` for the place's messages. `mark_read` clears unread. |
| `send_message` | Free text; only inside the 24-hour window. Marks the conversation as read. |
| `send_template` | `hello`, `book_again` or `reminder`. Works at any time; the text is fixed and in the customer's language. |

## Numbers

| Tool | Notes |
| --- | --- |
| `get_insights` | Manager. `from` … `to` (default the last 30 days, at most 62): visits, done, still ahead, cancelled, `did_not_come` and its percent, `taken`, `expected_from_visits_ahead`, customers and new ones, `by_staff` (`filled_percent`), `top_services`, `by_weekday`. |

## Local playground only

Offered by the server only when it runs on the developer's machine. They act as the customer, through the customer's own page.

| Tool | Notes |
| --- | --- |
| `customer_send_message` | A message from the customer; opens the 24-hour window. |
| `customer_find_times` | The times the customer is offered (grid, notice and how far ahead apply). |
| `customer_book` | Books as the customer; REQUESTED when the place's `auto_confirm` is off. |
| `customer_cancel`, `customer_reschedule` | Until `cancel_hours` before the appointment. |

## Error codes worth knowing

| Code | Means | Do |
| --- | --- | --- |
| `place_needed` | The person works in several places | Give `place_id`; ask the user which |
| `error.outside_hours`, `error.slot_taken`, `error.staff_service` | The time does not fit | Offer times from `find_free_times`; `force` only on the user's word |
| `error.wrong_status`, `error.too_early` | The appointment is not where the tool needs it | The answer carries `appointment_now` |
| `error.window_closed` | More than 24 hours since the customer wrote | `send_template` |
| `error.phone_taken` | The customer is already on the list | `list_customers` with the phone |
| `error.not_allowed` | The person's role does not allow it | Tell the user; do not retry |
| `error.staff_has_appointments` | The staff member has history | `update_staff` with `active: false` |
| `invalid_argument` | An id is mistyped or of the wrong kind | Copy it again from the tool the hint names |
