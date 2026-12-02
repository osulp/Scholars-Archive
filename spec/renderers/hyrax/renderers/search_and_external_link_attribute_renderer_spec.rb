# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Hyrax::Renderers::SearchAndExternalLinkAttributeRenderer do
  subject { Nokogiri::HTML(renderer.render) }

  let(:expected) { Nokogiri::HTML(tr_content) }

  describe '#attribute_to_html' do
    let(:field) { :search_and_external_link }
    let(:uri) { 'http://test.org/ns/TestSubject/TestLabel' }
    let(:label) { 'test label' }
    let(:label_uris) { { 'label' => label, 'uri' => uri } }
    let(:label_q) { 'test+label' }
    let(:renderer) { described_class.new(field, [label_uris.to_s], search_field: 'academic_affiliation_label') }
    let(:tr_content) do
      %(
      <tr>
      <th>Search and external link</th>
      <td><ul class="tabular"><li class="attribute attribute-search_and_external_link"><a href="/catalog?q=#{label_q}&search_field=academic_affiliation_label">#{label}</a><a aria-label="Open link in new window" class="btn" href="#{uri}" target="_blank"><i class="fa fa-external-link-square" aria-hidden="true"></i></a></li></ul></td>
      </tr>
      )
    end

    it {
      expect(subject).to be_equivalent_to(expected)
    }

    context 'with a URI label' do
      let(:label) { uri }
      let(:label_uris) { uri }
      let(:label_q) { CGI.escape(uri) }

      it {
        expect(subject).to be_equivalent_to(expected)
      }
    end

    context 'with a linked label' do
      let(:linked_data_string) { 'label$uri' }
      let(:linked_data_label) { 'label' }
      let(:linked_data_uri) { 'uri' }
      let(:renderer) { described_class.new(field, [linked_data_string.to_s], search_field: 'based_near_label') }
      let(:expected) { Nokogiri::HTML(tr_content) }
      let(:tr_content) do
        %(
      <tr>
      <th>Search and external link</th>
      <td><ul class="tabular"><li class="attribute attribute-search_and_external_link"><a href="/catalog?q=#{linked_data_label}&search_field=based_near_label">#{linked_data_label}</a><a aria-label="Open link in new window" class="btn" href="#{linked_data_uri}" target="_blank"><i class="fa fa-external-link-square" aria-hidden="true"></i></a></li></ul></td>
      </tr>
        )
      end

      it {
        expect(subject).to be_equivalent_to(expected)
      }
    end

    context 'with a URI and special characters' do
      let(:field) { :doi }
      let(:doi_uri) { 'http://dx.doi.org/10.1577/1548-8446(2007)32[540:DOASDD]2.0.CO;2' }
      let(:renderer) { described_class.new(field, [doi_uri], label: 'DOI') }
      let(:expected) { Nokogiri::HTML(tr_content) }
      let(:doi_uri_q) { CGI.escape(doi_uri) }
      let(:doi_uri_link) { Addressable::URI.escape(doi_uri) }
      let(:tr_content) do
        %(
      <tr>
       <th>DOI</th>
       <td><ul class="tabular"><li class="attribute attribute-doi">
       <a href="/catalog?q=#{doi_uri_q}&amp;search_field=doi">#{doi_uri}</a><a aria-label="Open link in new window" class="btn"
target="_blank" href="#{doi_uri_link}"><i class="fa fa-external-link-square" aria-hidden="true"></i></a>
       </li></ul></td>
       </tr>
        )
      end

      it {
        expect(subject).to be_equivalent_to(expected)
      }
    end

    context 'with a non-URI label' do
      let(:label) { 'Bob Ross' }
      let(:label_uris) { label }
      let(:label_q) { 'Bob+Ross' }
      let(:tr_content) do
        %(
        <tr>
        <th>Search and external link</th>
        <td><ul class="tabular"><li class="attribute attribute-search_and_external_link"><a href="/catalog?q=#{label_q}&search_field=academic_affiliation_label">#{label}</a></li></ul></td>
        </tr>
        )
      end

      it {
        expect(subject).to be_equivalent_to(expected)
      }
    end
  end
end
