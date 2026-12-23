# frozen_string_literal: true

require 'mindee'
require 'mindee/input/local_response'
require 'mindee/v2/product'
require 'mindee/v2/parsing/field'
require 'mindee/v2/product/extraction/extraction_response'

using Mindee::V2::Product::Extraction
using Mindee::V2::Parsing::Field

describe 'extraction response' do
  let(:extraction_path) { File.join(V2_PRODUCT_DATA_DIR, 'extraction') }
  let(:standard_field_rst_path) { File.join(extraction_path, 'standard_field_types.rst') }
  let(:raw_text_str_path) { File.join(extraction_path, 'raw_texts.txt') }

  def load_response(file_path)
    local_response = Mindee::Input::LocalResponse.new(File.join(extraction_path, file_path))
    local_response.deserialize_response(Mindee::V2::Product::Extraction::ExtractionResponse)
  end

  def load_standard_fields
    response = load_response('standard_field_types.json')

    active_options = response.inference.active_options
    expect(active_options).not_to be_nil
    expect(active_options.raw_text).to eq(true)

    fields = response.inference.result.fields
    expect(fields).to be_a(Mindee::V2::Parsing::Field::InferenceFields)

    fields
  end

  def test_simple_field_string(field)
    expect(field).not_to be_nil
    expect(field.value).to eq(field.string_value)
    expect { field.float_value }.to raise_error(RuntimeError, %r{not a float})
    expect { field.boolean_value }.to raise_error(RuntimeError, %r{not a boolean})
    expect(field.locations).to be_an(Array)
  end

  def test_object_sub_field_simple_string(field_name, sub_field)
    expect(field_name).to start_with('subfield_')
    test_simple_field_string(sub_field)
  end

  simple_field = Mindee::V2::Parsing::Field::SimpleField
  object_field = Mindee::V2::Parsing::Field::ObjectField
  list_field = Mindee::V2::Parsing::Field::ListField
  field_confidence = Mindee::V2::Parsing::Field::FieldConfidence

  it 'All properties are valid.' do
    response = load_response('financial_document/blank.json')

    fields = response.inference.result.fields
    expect(fields).not_to be_empty
    expect(fields).to be_a(Mindee::V2::Parsing::Field::InferenceFields)
    expect(fields.size).to eq(21)

    expect(fields).to have_key('taxes')
    expect(fields['taxes']).not_to be_nil
    expect(fields['taxes']).to be_a(list_field)
    expect(fields.get_list_field('taxes').items.length).to eq(0)

    expect(fields['supplier_address']).not_to be_nil
    expect(fields['supplier_address']).to be_a(object_field)

    getters = {
      list_field => :get_list_field,
      object_field => :get_object_field,
      simple_field => :get_simple_field,
    }
    fields.each do |key, value|
      getters.each do |field_class, getter|
        if value.is_a?(field_class)
          expect(fields.public_send(getter, key)).to be(value)
        else
          expect { fields.public_send(getter, key) }.to raise_error(TypeError, %r{Field #{key} is not})
        end
      end
    end

    fields.each_value do |entry|
      next if entry.is_a?(simple_field) && entry.value.nil?

      case entry
      when simple_field
        expect(entry.value).not_to be_nil
      when object_field
        expect(entry.fields).not_to be_nil
      when list_field
        expect(entry.items).not_to be_nil
      else
        raise "Unknown field type: #{entry.class}"
      end
    end
  end

  it 'Every exposed property is valid and consistent.' do
    response = load_response('financial_document/complete.json')
    inference = response.inference
    expect(inference).to be_a(Mindee::V2::Product::Extraction::ExtractionInference)
    job = inference.job
    expect(job).not_to be_nil
    expect(job).to be_a(Mindee::V2::Parsing::InferenceJob)
    expect(job.id).to eq('12345678-1234-1234-1234-jobid1234567')

    expect(inference).not_to be_nil
    expect(inference.id).to eq('12345678-1234-1234-1234-123456789abc')

    model = inference.model
    expect(model).not_to be_nil
    expect(model).to be_a(Mindee::V2::Parsing::InferenceModel)
    expect(model.id).to eq('12345678-1234-1234-1234-123456789abc')

    file = inference.file
    expect(file).not_to be_nil
    expect(file).to be_a(Mindee::V2::Parsing::InferenceFile)
    expect(file.name).to eq('complete.jpg')
    expect(file.file_alias).to be_nil
    expect(file.page_count).to eq(1)
    expect(file.mime_type).to eq('image/jpeg')

    active_options = inference.active_options
    expect(active_options).not_to be_nil
    expect(active_options).to be_a(Mindee::V2::Parsing::InferenceActiveOptions)
    expect(active_options.raw_text).to eq(false)
    expect(active_options.polygon).to eq(false)
    expect(active_options.confidence).to eq(false)
    expect(active_options.text_context).to eq(false)
    expect(active_options.rag).to eq(false)

    fields = inference.result.fields
    expect(fields).not_to be_empty
    expect(fields.size).to eq(21)

    date_field = fields.get_simple_field('date')
    expect(date_field).to be_a(simple_field)
    expect(date_field.value).to eq('2019-11-02')

    expect(fields).to have_key('taxes')
    taxes = fields.get_list_field('taxes')
    expect(taxes).to be_a(list_field)

    expect(taxes.items.length).to eq(1)
    expect(taxes.to_s).to be_a(String)
    expect(taxes.to_s).to_not be_empty

    first_tax_item = taxes.items.first
    expect(first_tax_item).to be_a(object_field)

    tax_item_obj = first_tax_item
    expect(tax_item_obj.fields.size).to eq(3)

    expect(fields).to have_key('line_items')
    line_items = fields.get_list_field('line_items')
    expect(line_items).not_to be_nil
    expect(line_items).to be_a(list_field)
    first_line_item = line_items.object_items[0]
    expect(first_line_item).to be_a(object_field)
    expect(first_line_item.get_simple_field('quantity').float_value).to eq(1.0)

    base_field = tax_item_obj.fields.get_simple_field('base')
    expect(base_field).to be_a(simple_field)
    expect(base_field.value).to eq(31.5)
    expect(base_field.float_value).to eq(31.5)

    expect(fields).to have_key('supplier_address')
    supplier_address = fields.get_object_field('supplier_address')
    expect(supplier_address).to be_a(object_field)
    expect(supplier_address.fields.size).to eq(9)
    expect(supplier_address.to_s).to be_a(String)
    expect(supplier_address.to_s).to_not be_empty

    country_field = supplier_address.fields.get_simple_field('country')
    expect(country_field).to be_a(simple_field)
    expect(country_field.string_value).to eq('USA')
    expect(country_field.to_s).to eq('USA')

    customer_addr = fields.get_object_field('customer_address')
    expect(customer_addr).to be_a(object_field)
    city_field = customer_addr.fields.get_simple_field('city')
    expect(city_field).to be_a(simple_field)
    expect(city_field.string_value).to eq('New York')

    expect(inference.result.raw_text).to be_nil
  end

  it 'All nested structures are typed correctly.' do
    response = load_response('deep_nested_fields.json')
    fields = response.inference.result.fields

    expect(fields['field_simple']).to be_a(simple_field)
    expect(fields['field_object']).to be_a(object_field)

    field_object = fields.get_object_field('field_object')
    expect(field_object.get_simple_field('sub_object_simple')).to be_a(simple_field)
    expect(field_object.get_list_field('sub_object_list')).to be_a(list_field)
    expect(field_object.get_object_field('sub_object_object')).to be_a(object_field)
    expect(field_object.simple_fields.length).to eq(1)
    expect(field_object.list_fields.length).to eq(1)
    expect(field_object.object_fields.length).to eq(1)
    lvl1 = field_object.fields
    expect(lvl1['sub_object_list']).to be_a(list_field)
    expect(lvl1['sub_object_list'].items).not_to be_empty
    expect(lvl1['sub_object_list'].items[0]).to be_a(object_field)
    expect(lvl1['sub_object_object']).to be_a(object_field)

    sub_object_object = lvl1.get_object_field('sub_object_object')
    expect(sub_object_object.list_fields.length).to eq(1)
    expect(sub_object_object.object_fields.length).to eq(1)
    expect(sub_object_object.get_list_field('sub_object_object_sub_object_list').items.length).to eq(1)
    expect(sub_object_object.get_simple_field('sub_object_object_sub_object_simple').string_value).to eq('value_6')
    lvl2 = sub_object_object.fields

    expect(lvl2['sub_object_object_sub_object_list']).to be_a(list_field)

    nested_list = lvl2.get_list_field('sub_object_object_sub_object_list')
    expect(nested_list.items).not_to be_empty
    expect(nested_list.items.first).to be_a(object_field)

    first_item_obj = nested_list.items.first
    deep_simple = first_item_obj.fields['sub_object_object_sub_object_list_simple']

    expect(deep_simple).to be_a(simple_field)
    expect(deep_simple.value).to eq('value_9')
  end

  it 'File properties are exposed.' do
    response = load_response('standard_field_types.json')
    inference = response.inference
    expect(inference).to be_a(Mindee::V2::Product::Extraction::ExtractionInference)

    file = inference.file
    expect(file).to be_a(Mindee::V2::Parsing::InferenceFile)
    expect(file.name).to eq('test-file-name.jpg')
    expect(file.mime_type).to eq('image/jpeg')
    expect(file.page_count).to eq(1)
    expect(file.file_alias).to be_nil
  end

  it 'Simple fields are recognised.' do
    fields = load_standard_fields

    # low-level access
    expect(fields['field_simple_string']).to be_a(simple_field)
    expect(fields.get('field_simple_string')).to be_a(simple_field)

    field_simple_string = fields.get_simple_field('field_simple_string')
    expect(field_simple_string).to be_a(simple_field)
    expect(field_simple_string.value).to eq('field_simple_string-value')
    expect(field_simple_string.string_value).to eq('field_simple_string-value')
    test_simple_field_string(field_simple_string)
    expect(field_simple_string.confidence).to eq(field_confidence::CERTAIN)
    expect(field_simple_string.locations.length).to eq(1)
    expect(field_simple_string.to_s).to eq('field_simple_string-value')

    field_simple_int = fields.get_simple_field('field_simple_int')
    expect(field_simple_int).to be_a(simple_field)
    expect(field_simple_int.value).to be_a(Float)
    expect(field_simple_int.value).to eq(field_simple_int.float_value)
    expect(field_simple_int.float_value).to eq(12.0)
    expect(field_simple_int.confidence).to eq(field_confidence::MEDIUM)
    expect { field_simple_int.string_value }.to raise_error(RuntimeError, %r{not a string})

    field_simple_float = fields.get_simple_field('field_simple_float')
    expect(field_simple_float).to be_a(simple_field)
    expect(field_simple_float.value).to be_a(Float)
    expect(field_simple_float.value).to eq(field_simple_float.float_value)
    expect(field_simple_float.value).to eq(1.1)
    expect(field_simple_float.float_value).to eq(1.1)
    expect { field_simple_float.string_value }.to raise_error(RuntimeError, %r{not a string})
    expect { field_simple_float.boolean_value }.to raise_error(RuntimeError, %r{not a boolean})
    expect(field_simple_float.confidence).to eq(field_confidence::HIGH)

    field_simple_zero = fields.get_simple_field('field_simple_zero')
    expect(field_simple_zero).to be_a(simple_field)
    expect(field_simple_zero.confidence).to eq(field_confidence::LOW)
    expect(field_simple_zero.value).to be_a(Float)
    expect(field_simple_zero.float_value).to eq(0.0)
    expect { field_simple_zero.string_value }.to raise_error(RuntimeError, %r{not a string})
    expect { field_simple_zero.boolean_value }.to raise_error(RuntimeError, %r{not a boolean})

    field_simple_bool = fields.get_simple_field('field_simple_bool')
    expect(field_simple_bool).to be_a(simple_field)
    expect([true, false]).to include(field_simple_bool.value)
    expect(field_simple_bool.value).to eq(true)
    expect(field_simple_bool.value).to eq(field_simple_bool.boolean_value)
    expect(field_simple_bool.boolean_value).to eq(true)
    expect(field_simple_bool.to_s).to eq('True')
    expect { field_simple_bool.string_value }.to raise_error(RuntimeError, %r{not a string})
    expect { field_simple_bool.float_value }.to raise_error(RuntimeError, %r{not a float})

    field_simple_null = fields.get_simple_field('field_simple_null')
    expect(field_simple_null).to be_a(simple_field)
    expect(field_simple_null.value).to be_nil
    expect(field_simple_null.string_value).to be_nil
    expect(field_simple_null.float_value).to be_nil
    expect(field_simple_null.boolean_value).to be_nil
    expect(field_simple_null.to_s).to eq('')
  end

  it 'Simple list fields are recognised.' do
    fields = load_standard_fields

    # low-level access
    expect(fields['field_simple_list']).to be_a(list_field)
    expect(fields.get('field_simple_list')).to be_a(list_field)

    field_simple_list = fields.get_list_field('field_simple_list')
    expect(field_simple_list).to be_a(list_field)

    # low-level access
    items = field_simple_list.items
    expect(items.length).to eq(2)
    expect(items[0]).to be_a(simple_field)
    expect(items[0].confidence).to eq(field_confidence::MEDIUM)
    expect(items[0].value).to be_a(String)
    items.each do |item|
      expect(item).to be_a(simple_field)
      test_simple_field_string(item)
      expect(item.locations.length).to eq(1)
    end

    # high level (typed) access
    simple_items = field_simple_list.simple_items
    expect(simple_items.length).to eq(2)
    expect(simple_items[0]).to be_a(simple_field)
    expect(simple_items[0].confidence).to eq(field_confidence::MEDIUM)
    simple_items.each do |entry|
      expect(entry).to be_a(simple_field)
      expect(entry.value).not_to be_nil
      test_simple_field_string(entry)
      expect(entry.locations.length).to eq(1)
    end

    expect { field_simple_list.object_items }.to raise_error(TypeError, %r{Invalid field type})
  end

  it 'Object field variants are recognised.' do
    fields = load_standard_fields

    # low-level access
    expect(fields['field_object']).to be_a(object_field)
    expect(fields.get('field_object')).to be_a(object_field)

    field_object = fields.get_object_field('field_object')
    expect(field_object).to be_a(object_field)
    expect(field_object.get_simple_field('subfield_1')).to be_a(simple_field)

    sub_fields_dynamic = field_object.fields
    expect(sub_fields_dynamic).to be_a(Mindee::V2::Parsing::Field::InferenceFields)
    expect(sub_fields_dynamic.size).to eq(2)
    dynamic_subfield_one = sub_fields_dynamic.get_simple_field('subfield_1')
    expect(dynamic_subfield_one.value).to be_a(String)
    expect(dynamic_subfield_one.confidence).to eq(field_confidence::HIGH)
    sub_fields_dynamic.each do |field_name, entry|
      expect(entry).to be_a(simple_field)
      expect(entry.value).not_to be_nil
      test_object_sub_field_simple_string(field_name, entry)
    end

    sub_fields_simple = field_object.simple_fields
    expect(sub_fields_simple.size).to eq(2)
    expect(sub_fields_simple['subfield_1'].confidence).to eq(field_confidence::HIGH)
    sub_fields_simple.each do |field_name, sub_field|
      test_object_sub_field_simple_string(field_name, sub_field)
    end
  end

  it 'Object list fields are recognised.' do
    fields = load_standard_fields

    # low-level access
    expect(fields['field_object_list']).to be_a(list_field)
    expect(fields.get('field_object_list')).to be_a(list_field)

    field_object_list = fields.get_list_field('field_object_list')
    expect(field_object_list).to be_a(list_field)

    items = field_object_list.items
    expect(items.length).to eq(2)
    expect(items[0]).to be_a(object_field)
    expect(items[0].fields.get_simple_field('subfield_1').confidence).to eq(field_confidence::LOW)
    items.each do |item|
      expect(item).to be_a(object_field)
      expect(item.fields.size).to eq(2)
    end

    object_items = field_object_list.object_items
    expect(object_items.length).to eq(2)
    expect(object_items[0]).to be_a(object_field)
    expect(object_items[0].simple_fields['subfield_1'].confidence).to eq(field_confidence::LOW)
    object_items.each do |entry|
      expect(entry).to be_a(object_field)
      expect(entry.fields).not_to be_nil
      item_fields = entry.simple_fields
      expect(item_fields.size).to eq(2)
      expect(entry.fields.get_simple_field('subfield_1').value).to be_a(String)
      item_fields.each do |field_name, subfield|
        test_object_sub_field_simple_string(field_name, subfield)
      end
    end

    expect { field_object_list.simple_items }.to raise_error(TypeError, %r{Invalid field type})
  end

  it 'Confidence and locations are usable.' do
    fields = load_standard_fields

    field_simple_string = fields.get_simple_field('field_simple_string')
    confidence = field_simple_string.confidence
    expect(confidence == field_confidence::CERTAIN).to be(true)
    expect(confidence.to_i).to eq(4)
    expect(confidence).to be >= field_confidence::CERTAIN
    expect(confidence).to be > field_confidence::MEDIUM
    expect(confidence).to be <= field_confidence::CERTAIN
    expect(confidence).not_to be < field_confidence::CERTAIN

    locations = field_simple_string.locations
    expect(locations.length).to eq(1)
    location = locations[0]

    polygon = location.polygon
    expect(polygon.length).to eq(4)
    expect(polygon[0].x).to eq(0.0)

    expect(location.page).to eq(0)
  end

  it 'Raw texts option is parsed and exposed.' do
    response = load_response('raw_texts.json')

    active_options = response.inference.active_options
    expect(active_options).not_to be_nil
    expect(active_options).to be_a(Mindee::V2::Parsing::InferenceActiveOptions)
    expect(active_options.rag).to eq(false)
    expect(active_options.raw_text).to eq(true)
    expect(active_options.polygon).to eq(false)
    expect(active_options.confidence).to eq(false)
    expect(active_options.text_context).to eq(false)
    expect(active_options.data_schema.replace).to eq(false)

    expect(response.inference.result.rag).to be_nil

    raw_text = response.inference.result.raw_text
    expect(raw_text).not_to be_nil
    expect(raw_text).to be_a(Mindee::V2::Parsing::RawText)

    expect(raw_text.to_s).to eq(File.read(raw_text_str_path, encoding: 'UTF-8'))

    expect(raw_text.pages.length).to eq(2)
    first = raw_text.pages.first
    expect(first).to be_a(Mindee::V2::Parsing::RawTextPage)
    expect(first.content).to eq('This is the raw text of the first page...')

    raw_text.pages.each do |page|
      expect(page).to be_a(Mindee::V2::Parsing::RawTextPage)
      expect(page.content).to be_a(String)
      expect(page.content).not_to be_empty
    end
  end

  it 'RST output is valid.' do
    response = load_response('standard_field_types.json')
    rst_string = File.read(standard_field_rst_path, encoding: 'UTF-8')

    expect(response.inference).not_to be_nil
    expect(response.inference.to_s).to eq(rst_string)
  end

  it 'Exposes polygon coordinates and confidence comparisons.' do
    response = load_response('financial_document/complete_with_coordinates.json')

    expect(response.inference).not_to be_nil

    date_field = response.inference.result.fields.get_simple_field('date')
    expect(date_field).to be_a(simple_field)
    expect(date_field.locations).to be_an(Array)
    expect(date_field.locations[0]).not_to be_nil
    expect(date_field.locations[0].page).to eq(0)

    polygon = date_field.locations[0].polygon
    expect(polygon.length).to eq(4)
    expect(polygon[0]).to be_a(Mindee::Geometry::Point)

    expect(polygon[0].x).to eq(0.948979073166918)
    expect(polygon[0].y).to eq(0.23097924535067715)

    expect(polygon[1][0]).to eq(0.85422)
    expect(polygon[1][1]).to eq(0.230072)

    expect(polygon[2][0]).to eq(0.8540899268330819)
    expect(polygon[2][1]).to eq(0.24365775464932288)

    expect(polygon[3][0]).to eq(0.948849)
    expect(polygon[3][1]).to eq(0.244565)

    centroid = polygon.centroid
    expect(centroid.x).to eq(0.9015345)
    expect(centroid.y).to eq(0.23731850000000002)

    confidence = date_field.confidence
    expect(confidence).to be_a(field_confidence)
    # equality
    expect(confidence).to eq(field_confidence::MEDIUM)
    expect(confidence).to eq('Medium')
    expect(confidence).to eq(2)
    expect(confidence.to_s).to eq('Medium')
    expect(confidence.to_i).to eq(2)
    # strict comparison
    expect(confidence).to be > field_confidence::LOW
    expect(confidence).to be < field_confidence::CERTAIN
    # less than or equal
    expect(confidence).to be_lteql(field_confidence::HIGH)
    expect(confidence).to be_lteql('High')
    expect(confidence).to be_lteql(3)
    expect(confidence).to be <= field_confidence::MEDIUM
    expect(confidence).to be <= field_confidence::CERTAIN
    # greater than or equal
    expect(confidence).to be_gteql(field_confidence::LOW)
    expect(confidence).to be_gteql('Low')
    expect(confidence).to be_gteql(1)
    expect(confidence).to be >= field_confidence::MEDIUM
  end

  it 'RAG metadata is exposed when matched.' do
    response = load_response('rag_matched.json')
    inference = response.inference
    expect(inference).to be_a(Mindee::V2::Product::Extraction::ExtractionInference)

    rag = inference.result.rag
    expect(rag).to be_a(Mindee::V2::Parsing::RAGMetadata)
    expect(rag.retrieved_document_id).to eq('12345abc-1234-1234-1234-123456789abc')
    expect(inference.active_options.rag).to eq(true)
  end

  it 'RAG metadata is exposed when not matched.' do
    response = load_response('rag_not_matched.json')
    inference = response.inference
    expect(inference).to be_a(Mindee::V2::Product::Extraction::ExtractionInference)

    rag = inference.result.rag
    expect(rag).to be_a(Mindee::V2::Parsing::RAGMetadata)
    expect(rag.retrieved_document_id).to be_nil
    expect(inference.active_options.rag).to eq(true)
  end

  it 'Computed fields deserialize successfully when all are filled.' do
    response = load_response('postprocessing/response_all_filled.json')
    inference = response.inference
    expect(inference).not_to be_nil

    computed_fields = inference.result.computed_fields
    expect(computed_fields).to be_a(Mindee::V2::Parsing::Postprocessing::ComputedFields)
    expect(computed_fields.size).to eq(5)
    expect(computed_fields.get_simple_field('is_adult').value).to be(true)
    expect(computed_fields.get_simple_field('complete_address').value)
      .to eq('123 ANY STREET, TORONTO, ON, MOM OMO, Canada')
    expect(computed_fields.get_simple_field('days_valid').value).to eq(-924.0)
    expect(computed_fields.get_simple_field('days_valid').value).to be_a(Float)
    expect(computed_fields.get_list_field('given_names_list').items.size).to eq(2)

    holder = computed_fields.get_object_field('holder')
    expect(holder).not_to be_nil
    expect(holder.get_list_field('given_names').items.size).to eq(2)
    expect(holder.get_list_field('given_names').simple_items.first.value).to eq('JANE')
    expect(holder.get_simple_field('surnames').value).to eq('DOE')
    expect(holder.get_simple_field('date_of_birth').value).to eq('1975-11-20')
    expect(holder.get_simple_field('age').value).to eq(51.0)
    expect(holder.get_simple_field('age').value).to be_a(Float)
    expect(holder.get_object_field('details').get_simple_field('city').value).to eq('TORONTO')

    rst_string = File.read(File.join(extraction_path, 'postprocessing', 'response_all_filled.rst'), encoding: 'UTF-8')
    expect(response.to_s).to eq(rst_string)
  end

  it 'Computed field error details are exposed.' do
    response = load_response('postprocessing/response_errors.json')
    inference = response.inference
    expect(inference).not_to be_nil

    computed_fields = inference.result.computed_fields
    expect(computed_fields).not_to be_nil
    expect(computed_fields.size).to eq(5)

    error_field = computed_fields.get_simple_field('complete_address')
    expect(error_field.value).to be_nil
    expect(error_field.error).to be_a(Mindee::V2::Parsing::Postprocessing::PostprocessingError)
    expect(error_field.error.code).to eq('POSTPROC-001')
    expect(error_field.error.title).to eq('Postprocessing Input Error')
    expect(error_field.error.detail).to include('no populated components')

    holder_field = computed_fields.get_object_field('holder')
    expect(holder_field).not_to be_nil
    expect(holder_field.fields).not_to be_nil
    expect(holder_field.fields).to be_empty
    expect(holder_field.error).to be_a(Mindee::V2::Parsing::Postprocessing::PostprocessingError)
    expect(holder_field.error.code).to eq('POSTPROC-002')
    expect(holder_field.error.title).to eq('Postprocessing Execution Error')
    expect(holder_field.error.detail).to include('compute object')
  end

  it 'Text context is present and true when enabled.' do
    response = load_response('text_context_enabled.json')
    inference = response.inference
    expect(inference).to be_a(Mindee::V2::Product::Extraction::ExtractionInference)
    expect(inference.active_options.text_context).to be(true)
  end

  it 'Data schema is present and true when enabled.' do
    response = load_response('data_schema_replace.json')
    inference = response.inference
    expect(inference).to be_a(Mindee::V2::Product::Extraction::ExtractionInference)
    expect(inference.result.fields.get_simple_field('test_replace').string_value).to eq('a test value')

    expect(inference.active_options.data_schema.replace).to eq(true)
  end
end
