# frozen_string_literal: true

require 'json'
require 'mindee'
require_relative '../../../data'

require 'mindee/v2/product/extraction/params/data_schema'
require 'mindee/v2/product/extraction/params/extraction_parameters'

describe Mindee::V2::Product::Extraction::Params::ExtractionParameters do
  let(:model_id) { 'test-model-id' }
  let(:replace_path) { File.join(V2_PRODUCT_DATA_DIR, 'extraction', 'data_schema_replace_param.json') }
  let(:data_schema_dict) { JSON.parse(File.read(replace_path)) }
  let(:data_schema_string) { data_schema_dict.to_h.to_json }
  let(:data_schema_instance) { Mindee::V2::Product::Extraction::Params::DataSchema.new(data_schema_dict) }

  it 'should init with only required parameters' do
    product_params = described_class.new(model_id)
    expect(product_params.model_id).to eq(model_id)

    request_params = product_params.request_parameters
    expect(request_params['model_id']).to eq(model_id)
    expect(request_params).not_to have_key('alias')
    expect(request_params).not_to have_key('webhook_ids')
    expect(request_params).not_to have_key('rag')
    expect(request_params).not_to have_key('raw_text')
    expect(request_params).not_to have_key('polygon')
    expect(request_params).not_to have_key('confidence')
    expect(request_params).not_to have_key('text_context')
    expect(request_params).not_to have_key('data_schema')
  end

  it 'should init with all parameters' do
    product_params = described_class.new(
      model_id,
      file_alias: 'test-alias',
      webhook_ids: ['webhook-1', 'webhook-2'],
      rag: true,
      raw_text: false,
      polygon: true,
      confidence: false,
      text_context: 'test context',
      data_schema: data_schema_string
    )

    request_params = product_params.request_parameters
    expect(request_params['model_id']).to eq(model_id)
    expect(request_params['alias']).to eq('test-alias')
    expect(request_params['webhook_ids']).to eq('webhook-1,webhook-2')
    expect(request_params['rag']).to eq('true')
    expect(request_params['raw_text']).to eq('false')
    expect(request_params['polygon']).to eq('true')
    expect(request_params['confidence']).to eq('false')
    expect(request_params['text_context']).to eq('test context')
    expect(request_params['data_schema']).to eq(data_schema_string)
  end

  it 'should load from a hash' do
    product_params = described_class.from_hash(
      params: {
        model_id: model_id,
        file_alias: 'test-alias',
        webhook_ids: ['webhook-1', 'webhook-2'],
        rag: true,
        raw_text: false,
        polygon: true,
        confidence: false,
        text_context: 'test context',
        data_schema: data_schema_string,
      }
    )

    expect(product_params.model_id).to eq(model_id)
    expect(product_params.file_alias).to eq('test-alias')
    expect(product_params.webhook_ids).to eq(['webhook-1', 'webhook-2'])
    expect(product_params.rag).to eq(true)
    expect(product_params.raw_text).to eq(false)
    expect(product_params.polygon).to eq(true)
    expect(product_params.confidence).to eq(false)
    expect(product_params.text_context).to eq('test context')
    expect(product_params.data_schema.to_s).to eq(data_schema_string)
  end

  it 'should raise an error if model_id is empty' do
    expect do
      described_class.new('')
    end.to raise_error(Mindee::Error::MindeeInputError, 'Model ID is required.')
  end

  describe 'Data Schema' do
    describe "shouldn't replace when unset" do
      it 'should leave unset when not provided' do
        param = Mindee::V2::Product::Extraction::Params::ExtractionParameters.new(
          'dummy-model'
        )
        expect(param.data_schema).to be_nil
      end

      it 'should initialize with string' do
        param = Mindee::V2::Product::Extraction::Params::ExtractionParameters.new(
          'dummy-model',
          data_schema: data_schema_string
        )
        expect(param.data_schema.to_s).to eq(data_schema_string)
      end

      it 'should initialize with hash' do
        param = Mindee::V2::Product::Extraction::Params::ExtractionParameters.new(
          'dummy-model',
          data_schema: data_schema_dict
        )
        expect(param.data_schema.to_s).to eq(data_schema_string)
      end

      it 'should initialize with DataSchema object' do
        param = Mindee::V2::Product::Extraction::Params::ExtractionParameters.new(
          'dummy-model',
          data_schema: data_schema_instance
        )
        expect(param.data_schema.to_s).to eq(data_schema_string)
      end
    end
  end
end
