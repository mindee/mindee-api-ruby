# frozen_string_literal: true

require 'mindee'
require 'mindee/v2/product/ocr/params/ocr_parameters'

describe Mindee::V2::Product::OCR::Params::OCRParameters do
  let(:model_id) { 'test-model-id' }

  it 'should init with only required parameters' do
    product_params = described_class.new(model_id)

    request_params = product_params.request_parameters
    expect(request_params['model_id']).to eq(model_id)
    expect(request_params).not_to have_key('alias')
    expect(request_params).not_to have_key('webhook_ids')
  end

  it 'should init with all parameters' do
    product_params = described_class.new(
      model_id,
      file_alias: 'test-alias',
      webhook_ids: ['webhook-1', 'webhook-2']
    )

    request_params = product_params.request_parameters
    expect(request_params['model_id']).to eq(model_id)
    expect(request_params['alias']).to eq('test-alias')
    expect(request_params['webhook_ids']).to eq('webhook-1,webhook-2')
  end

  it 'should load from a hash' do
    product_params = described_class.from_hash(
      params: {
        model_id: model_id,
        file_alias: 'test-alias',
        webhook_ids: ['webhook-1', 'webhook-2'],
      }
    )

    expect(product_params.model_id).to eq(model_id)
    expect(product_params.file_alias).to eq('test-alias')
    expect(product_params.webhook_ids).to eq(['webhook-1', 'webhook-2'])
  end

  it 'should raise an error if model_id is empty' do
    expect do
      described_class.new('')
    end.to raise_error(Mindee::Error::MindeeInputError, 'Model ID is required.')
  end
end
