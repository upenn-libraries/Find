# Find 2.0 design direction: guide for reviewers

This branch applies the Penn Libraries design system's page layout to Find and redesigns four areas on top of it.
It is offered for review and discussion, in whole or in parts. This guide says what changed, what it costs when we
upgrade Blacklight, and which parts are meant to be copied into Finding Aids and Digital Collections.

## What changed

| Area | Summary | Start reading at |
|---|---|---|
| Page layout | Design system header, breadcrumb band with the page's h1 and lede, CSS grid in place of Bootstrap rows and columns | `app/views/layouts/blacklight/base.html.erb`, `LayoutHelper`, `BreadcrumbsHelper` |
| Search results | Sort moved into the sidebar above the facets. Toolbar of constraints above the results. "Beyond the catalog" aside previews the search in Articles+. A search with no results is a landing page. | `app/views/catalog/_search_results.html.erb`, `Catalog::SearchHeaderComponent`, `Catalog::SidebarComponent`, `app/views/shared/_search_aside.html.erb` |
| Holdings and requesting | Brief holdings are one line of text per option. On a record, options are an accordion with the request form inside. Status wording comes from one place. | `Inventory::Brief::EntryComponent`, `Inventory::Full::OptionsComponent`, `Inventory::List::Entry::Physical::Status`, `Fulfillment::Outcome` |
| Shelf and account | The shelf lists loans, holds and scans with the same sort, filter and constraint components as search results. Each entry has a page with its steps. | `app/views/account/requests/index.html.erb`, `Account::Shelf*Component`, `app/services/shelf` |
| Record page | Title in the band, tools as a row or menu, bookmark as a toggle button | `Catalog::ShowDocumentComponent`, `Catalog::ShowToolsComponent`, `Catalog::BookmarkComponent` |

The design system is loaded at the version in `config/settings.yml` (`pennlibs_web_version`).

## Conventions used

- Stylesheets keep the existing prefixes: `bl-` overrides Blacklight, `bs-` overrides Bootstrap, `fi-` is Find's own.
  Selectors are flat BEM (`.fi-block__element`, `.fi-block--modifier`). Nesting is kept for a state or media query
  on the same block. Values come from design system tokens (`--pl-*`).
- Icons are SVG files in `app/assets/images/icons`, rendered inline with `IconHelper#untitled_icon`.
- All copy is in `config/locales`, in sentence case.
- Stimulus controllers are small and each has a usage example at the top of its file.
- New components, services and helpers have specs beside the existing ones.

## Blacklight overrides and upgrading

Every file that copies or extends something in the Blacklight gem has a header comment naming the version it was
taken from (v9.2.1) and what was changed. When upgrading, diff each file below against the gem's new version of the
same file. "Shadows" means the file sits at the gem's own path and replaces it; a subclass is set through
`blacklight_config` or rendered directly.

Risk is how likely an upgrade is to need changes here: low is a few lines or a subclass using public methods, high is
a large copy or one that reaches into private methods.

### New on this branch

| File (under `app/`) | Relation to the gem | What differs | Risk |
|---|---|---|---|
| `components/blacklight/constraint_layout_component.html.erb` | Shadows the template | Adds a class to the label and labels a keyword search | Low |
| `components/catalog/sort_component.rb`, `sort_dropdown_component.rb` | Subclasses of `Response::SortComponent` and `System::DropdownComponent` | Sentence-case button label. Uses the gem's `dropdown_class` hook. | Low |
| `components/catalog/results_title_component.{rb,html.erb}` | Subclass of `DocumentTitleComponent`, template copied | No Bootstrap row; counter and title inside the design system's expand text | Low |
| `components/catalog/advanced_search/constraint_component.rb` | Subclass of `ConstraintComponent` | Removing a constraint returns to the advanced search form | Low |
| `components/catalog/bookmark_icon_component.rb` | Subclass of `Icons::IconComponent` | Different SVGs, same class names | Low |
| `views/layouts/blacklight.html.erb` | Shadows the layout | Three class attributes: Bootstrap column and order classes removed | Low |
| `views/bookmarks/_tools.html.erb` | Shadows the partial | Two class strings | Low |
| `views/catalog/_email_form.html.erb` | Shadows the partial | Stacked fields, cancel button, design system buttons | Low |
| `views/catalog/citation.html.erb` | Shadows the view | Citations as a description list. Reads `CitationComponent::DEFAULT_FORMATS`. | Medium |

### Existing on main, changed on this branch

| File (under `app/`) | What differs from the gem | Risk |
|---|---|---|
| `views/layouts/blacklight/base.html.erb` | The largest copy. Head assets, design system header and band, flash above main, no `.row`, three extra `content_for` regions (`:page_intro`, `:search_aside`, `:results_footer`). | High |
| `components/catalog/advanced_search_form_component.{rb,html.erb}` | Overrides four of the gem's methods, including private ones, and copies the template | High |
| `views/catalog/_search_results.html.erb` | Header and constraints rendered in the container header; landing page when there are no results; aside and partner search | Medium |
| `views/catalog/index.html.erb` | Sidebar also rendered in an offcanvas; no sidebar without results | Medium |
| `views/catalog/_show_main_content.html.erb`, `components/catalog/show_document_component.{rb,html.erb}` | Breadcrumb; title moved to the band; tools row; inventory aside | Medium |
| `components/catalog/page_header_component.{rb,html.erb}` | Overrides `render?`; template replaced | Medium |
| `components/catalog/bookmark_component.{rb,html.erb}` | Template replaced by a toggle button with its own Stimulus controller | Medium |
| `components/catalog/search_bar_component.html.erb` | Form copied and wrapped in `pennlibs-autocomplete` | Medium |
| `views/bookmarks/index.html.erb` | Breadcrumbs, page intro, toolbars, confirmation modal | Medium |
| `components/catalog/search_header_component.html.erb` | Toolbar of constraints and buttons | Low |
| `components/catalog/sidebar_component.{rb,html.erb}` | One line added to the gem's template to render the sort dropdown | Low |
| `components/catalog/constraints_component.html.erb` | "All" pill, edit search button | Low |
| `components/catalog/server_item_pagination_component.{rb,html.erb}`, `server_applied_params_component.*` | Design system buttons; disabled Previous and Next | Low |
| `components/catalog/show_tools_component.*`, `document_title_component.*`, `document_metadata_component.rb` | Templates replaced or default classes changed | Low |
| `components/blacklight/facet_field_pagination_component.html.erb`, `facets/field_component.html.erb`, `system/modal_component.html.erb` | Class names only | Low |
| `views/catalog/_document_list`, `_results_pagination`, `_search_results_header`, `_zero_results`, `facet`, `advanced_search`, `_advanced_search_help`, `_home_text`; `views/layouts/catalog_result.html.erb` | Small or wholly local | Low |

### Removed on this branch

- `views/catalog/_sort_and_per_page.html.erb`. Sort is rendered by the sidebar; per page by `_results_pagination`.
- `config.show.show_header_tools_component` and the `:sort_widget` collection tool in `CatalogController`.

### Reusing Blacklight components for data that is not from Solr

The shelf renders Blacklight's own facet, constraint and dropdown components with small structs that answer the
methods those components call (`Account::ShelfListingFiltersComponent`, `ShelfConstraintsComponent`,
`ShelfSortComponent`). If an upgrade makes a component ask for more, the struct needs the new method.

## Copying the layout into the sibling apps

These pieces have no Find business logic and are meant to be copied as they are. App-specific words are in locale
files.

| Piece | Files |
|---|---|
| Page layout: header, breadcrumb band, page title and lede | `views/layouts/blacklight/base.html.erb`, `LayoutHelper#page_title` and `#page_intro`, `fi-index.css` (spacing rules at the top), `fi-web-components.css` |
| Breadcrumbs | `BreadcrumbsHelper`, `BreadcrumbsComponent`, `BreadcrumbComponent`, `fi-breadcrumb.css` |
| Results grid, toolbar and sidebar sort | `fi-index.css`, `bl-constraint.css`, `fi-sort.css`, `Catalog::SearchHeaderComponent`, `Catalog::SidebarComponent`, `Catalog::SortComponent`, `Catalog::SortDropdownComponent`, `blacklight/constraint_layout_component.html.erb` |
| "Beyond the catalog" aside | `views/shared/_search_aside.html.erb`, `fi-search-aside.css`, `aside_toggle_controller.js`, `details_memory_controller.js`, `CatalogHelper#search_aside_hidden?`. The hidden state is the cookie `pennlibs_search_aside` on `library.upenn.edu`, so all sites share it. Each app supplies its own results inside the aside. |
| Icons | `IconHelper`, `app/assets/images/icons`, `fi-icon.css` |
| Bootstrap and Blacklight restyling | all `bs-*.css`, `bl-root.css`, `bl-flash-messages.css`, `bl-facet.css`, `bl-document.css` |
| Small patterns | `fi-toolbar.css`, `fi-button.css`, `fi-details.css`, `fi-popover.css` with `popover_controller.js`, `bs-tooltip.css` with `tooltip_controller.js`, `bs-placeholder.css`, `fi-stepper.css` |
| Record page chrome | `Catalog::PageHeaderComponent` with `record_keys_controller.js`, `Catalog::ShowToolsComponent`, `Catalog::BookmarkComponent` with `bookmark_controller.js` and `bl-bookmark.css` |

Seams to know about when copying:

- `Catalog::HeaderComponent` is generic (alerts, `pennlibs-header`, search slot) except for Find's menu cards.
  Copy the shell and replace the menu slot.
- `LayoutHelper#container_classes` adds `fi-home` and `fi-no-results`, which `fi-index.css` uses.
- `base.html.erb` yields `:search_aside` and `:results_footer`. They render nothing when unused.

Find only: everything under `inventory`, `fulfillment`, `shelf` and `account`, the MARC view, the cataloging error
form, the login page and the advanced search range fields.
