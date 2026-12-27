# frozen_string_literal: true

RSpec.describe Ykutils::StringUtils do
  subject(:utils) { Object.new.extend(described_class) }

  describe "#nil_to_nullstring" do
    it("returns an empty string for nil") { expect(utils.nil_to_nullstring(nil)).to eq("") }
    it("preserves whitespace") { expect(utils.nil_to_nullstring("  text  ")).to eq("  text  ") }
  end

  describe "#get_normalized_string" do
    it("returns an empty string for nil") { expect(utils.get_normalized_string(nil)).to eq("") }
    it("trims only outer whitespace") { expect(utils.get_normalized_string("\t two  words \n")).to eq("two  words") }
  end

  describe "#normal_string?" do
    it("accepts a path with outer whitespace") { expect(utils.normal_string?("  C:/data-1/file_2.txt\n")).to be(true) }

    [nil, "", " \t", "two words", "file?.txt"].each do |value|
      it "rejects #{value.inspect}" do
        expect(utils.normal_string?(value)).to be(false)
      end
    end
  end

  describe "#get_basename_ext" do
    {
      "." => ["", ""],
      "v1.2/README" => ["README", ""],
      "data/資料.csv" => %w[資料 csv],
      "archive.tar.gz" => ["archive.tar", "gz"]
    }.each do |path, parts|
      it "splits #{path.inspect} into #{parts.inspect}" do
        expect(utils.get_basename_ext(Pathname.new(path))).to eq(parts)
      end
    end
  end

  describe "#make_content_from_template" do
    it "replaces known tags on each line and preserves unknown tags" do
      lines = ["@name@: @count@", "@name@: @other@"]
      values = { "name" => "items", "count" => "3" }

      expect(utils.make_content_from_template(lines, values, "@")).to eq(["items: 3", "items: @other@"])
    end

    it "replaces only the first occurrence of each tag per line" do
      lines = ["%word% %word%", "%word%"]

      expect(utils.make_content_from_template(lines, { "word" => "hello" }, "%")).to eq(["hello %word%", "hello"])
    end
  end
end
