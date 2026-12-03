# frozen_string_literal: true

require 'mindee'
require 'mindee/v2/product/classification/params/classification_parameters'

describe Mindee::V2::Product::Classification::Params::ClassificationParameters do
  let(:model_id) { 'test-model-id' }

  it 'should init with only required parameters' do
    product_params = described_class.new(model_id)

    request_params = product_params.request_parameters
    expect(request_params['model_id']).to eq(model_id)
    expect(request_params).not_to have_key('alias')
    expect(request_params).not_to have_key('webhook_ids')
    expect(request_params).not_to have_key('extraction_text_context')
  end

  it 'should init with all parameters' do
    product_params = described_class.new(
      model_id,
      file_alias: 'test-alias',
      webhook_ids: ['webhook-1', 'webhook-2'],
      extraction_text_context: 'context'
    )

    request_params = product_params.request_parameters
    expect(request_params['model_id']).to eq(model_id)
    expect(request_params['alias']).to eq('test-alias')
    expect(request_params['webhook_ids']).to eq('webhook-1,webhook-2')
    expect(request_params['extraction_text_context']).to eq('context')
  end

  it 'should load from a hash' do
    product_params = described_class.from_hash(
      params: {
        model_id: model_id,
        file_alias: 'test-alias',
        webhook_ids: ['webhook-1', 'webhook-2'],
        extraction_text_context: 'context',
      }
    )

    expect(product_params.model_id).to eq(model_id)
    expect(product_params.file_alias).to eq('test-alias')
    expect(product_params.webhook_ids).to eq(['webhook-1', 'webhook-2'])
    expect(product_params.extraction_text_context).to eq('context')
  end

  it 'should raise an error if extraction_text_context is not a string' do
    expect do
      described_class.new(model_id, extraction_text_context: 123)
    end.to raise_error(Mindee::Error::MindeeInputError, 'Extraction text context must be a string.')
  end

  it 'should raise an error if model_id is empty' do
    expect do
      described_class.new('')
    end.to raise_error(Mindee::Error::MindeeInputError, 'Model ID is required.')
  end
end
