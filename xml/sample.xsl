<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:output method="html" encoding="UTF-8" doctype-system="about:legacy-compat"/>
  <xsl:decimal-format name="money" decimal-separator="." grouping-separator=","/>
  <xsl:template match="/invoice">
    <html lang="en">
      <head>
        <title><xsl:value-of select="concat(seller/name, ' ', @number)"/></title>
        <meta name="viewport" content="width=device-width, initial-scale=1"/>
        <style>
          body { margin: 0; background: #dfe7f2; color: #1d2433; font: 16px/1.55 Georgia, "Times New Roman", serif; font-variant-numeric: lining-nums; }
          main { max-width: 760px; margin: 40px auto; background: #fff; box-shadow: 0 12px 34px rgb(29 36 51 / .16); }
          header { display: flex; flex-wrap: wrap; justify-content: space-between; align-items: end; gap: 12px; padding: 34px 48px 26px; background: #1f4f9c; color: #fff; }
          h1 { margin: 0; font-size: 34px; line-height: 1.1; }
          header p, address p { margin: 0; }
          section { padding: 30px 48px 40px; }
          .two { display: flex; flex-wrap: wrap; gap: 24px 80px; }
          address { font-style: normal; }
          small { display: block; color: #5c6780; }
          table { width: 100%; margin: 30px 0 18px; border-collapse: collapse; }
          th, td { padding: 11px 0; border-bottom: 1px solid #d5dcea; text-align: left; vertical-align: top; }
          th { color: #5c6780; font-weight: normal; }
          .n { text-align: right; font-variant-numeric: lining-nums tabular-nums; white-space: nowrap; padding-left: 28px; }
          th:first-child { width: 100%; }
          tfoot td { border: 0; padding: 6px 0; }
          tfoot tr:last-child td { border-top: 2px solid #1f4f9c; padding-top: 12px; font-size: 21px; font-weight: bold; color: #1f4f9c; }
          @media (max-width: 560px) { main { margin: 0; } header, section { padding-inline: 20px; } .n { padding-left: 12px; } tfoot tr:last-child td { font-size: 17px; } }
        </style>
      </head>
      <body>
        <main>
          <header>
            <h1>Invoice</h1>
            <p><xsl:value-of select="@number"/><br/><xsl:value-of select="@date"/></p>
          </header>
          <section>
            <div class="two">
              <xsl:apply-templates select="seller | buyer"/>
            </div>
            <table>
              <thead><tr><th>Item</th><th class="n">Quantity</th><th class="n">Price</th><th class="n">Amount</th></tr></thead>
              <tbody><xsl:apply-templates select="item"/></tbody>
              <tfoot>
                <tr><td colspan="3">VAT <xsl:value-of select="tax/@rate"/>%</td><td class="n"><xsl:value-of select="tax"/></td></tr>
                <tr>
                  <td colspan="3">To pay by <xsl:value-of select="@due"/></td>
                  <td class="n"><xsl:value-of select="concat(@currency, ' ')"/><xsl:call-template name="total"><xsl:with-param name="left" select="item"/></xsl:call-template></td>
                </tr>
              </tfoot>
            </table>
            <small>This page was made by the style sheet that the file names. The file itself holds only the data.</small>
          </section>
        </main>
      </body>
    </html>
  </xsl:template>
  <xsl:template match="seller | buyer">
    <address>
      <small><xsl:choose><xsl:when test="self::seller">From</xsl:when><xsl:otherwise>For</xsl:otherwise></xsl:choose></small>
      <p><strong><xsl:value-of select="name"/></strong></p>
      <p><xsl:value-of select="street"/></p>
      <p><xsl:value-of select="town"/></p>
    </address>
  </xsl:template>
  <xsl:template match="item">
    <tr>
      <td><xsl:value-of select="name"/><xsl:if test="text"><small><xsl:value-of select="text"/></small></xsl:if></td>
      <td class="n"><xsl:value-of select="@quantity"/></td>
      <td class="n"><xsl:value-of select="@price"/></td>
      <td class="n"><xsl:value-of select="format-number(@quantity * @price, '#,##0.00', 'money')"/></td>
    </tr>
  </xsl:template>
  <!-- Adds up quantity times price, one item after the other, then the tax -->
  <xsl:template name="total">
    <xsl:param name="left"/>
    <xsl:param name="sum" select="0"/>
    <xsl:choose>
      <xsl:when test="$left">
        <xsl:call-template name="total">
          <xsl:with-param name="left" select="$left[position() &gt; 1]"/>
          <xsl:with-param name="sum" select="$sum + $left[1]/@quantity * $left[1]/@price"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise><xsl:value-of select="format-number($sum + tax, '#,##0.00', 'money')"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
</xsl:stylesheet>
